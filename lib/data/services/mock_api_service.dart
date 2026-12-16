import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:collection/collection.dart';

import '../models/alert_model.dart';
import '../models/auth_result.dart';
import '../models/contact_preferences.dart';
import '../models/hotspot.dart';
import '../models/parking_lot.dart';
import '../models/permit.dart';
import '../models/police_report.dart';
import '../models/vehicle.dart';
import 'api_service.dart';

/// In-memory backend for UI development. It imitates the server rules so the
/// Phase 2 flows can be demoed end to end:
///  - OTP is always 123456
///  - phone 3000000001 logs in as police, 3000000002 as lot admin
///  - quiet hours, 2/5/10 min re-notification, backup contact and police
///    deadlines run on timers here; on a real backend they run server-side.
class MockApiService implements ApiService {
  MockApiService() {
    _seed();
  }

  /// 1 = real time. Use 30 or 60 to squeeze minutes into seconds when demoing
  /// escalations and deadlines.
  static const demoSpeed = 1;
  Duration _min(num minutes) => Duration(milliseconds: (minutes * 60000 / demoSpeed).round());

  // Demo vehicle with a fixed token so the scan page mock and the police
  // "short code" field work out of the box.
  static const demoToken = 'q7Xk2mPz9LwR4tVb8NcY1A';
  static const demoShortCode = 'PK482X';

  final _rng = Random.secure();
  final _vehicles = <Vehicle>[];
  final _alerts = <AlertModel>[];
  final _reports = <PoliceReport>[];
  final _reportAlert = <String, String>{}; // reportId -> alertId
  final _blocked = <BlockedScanner>[];
  final _timers = <String, List<Timer>>{}; // alertId -> escalation timers
  final _incoming = StreamController<AlertModel>.broadcast();

  var _prefs = const ContactPreferences();
  var _session = '';
  var _role = UserRole.owner;
  UserRole? _pendingRole;
  String? _officerId;
  ParkingLot? _lot;

  Future<void> _latency([int ms = 400]) => Future.delayed(Duration(milliseconds: ms));

  /// 128-bit random, URL-safe token. Production: generated server-side.
  String _token() => base64Url.encode(List<int>.generate(16, (_) => _rng.nextInt(256))).replaceAll('=', '');

  String _shortCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(6, (_) => chars[_rng.nextInt(chars.length)]).join();
  }

  QrToken _newQr() => QrToken(token: _token(), shortCode: _shortCode(), createdAt: DateTime.now());

  /// Anonymous vehicle ID used by police and lot admins instead of identity.
  String _ref(String id) => 'V-${(id.hashCode & 0xFFFF).toRadixString(16).toUpperCase().padLeft(4, '0')}';

  void _seed() {
    _vehicles.addAll([
      Vehicle(
        id: 'v1',
        plate: 'ICT-AB-482',
        make: 'Toyota',
        model: 'Corolla',
        color: 'White',
        qr: QrToken(token: demoToken, shortCode: demoShortCode, createdAt: DateTime.now()),
      ),
      Vehicle(id: 'v2', plate: 'LEB-7319', make: 'Suzuki', model: 'Cultus', color: 'Silver', qr: _newQr()),
    ]);
    final now = DateTime.now();
    _alerts.addAll([
      AlertModel(
        id: 'a1',
        vehicleId: 'v1',
        reason: AlertReason.blocking,
        note: "Blue Civic behind you can't get out.",
        lotName: 'Centaurus Mall, Level B1',
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      AlertModel(
        id: 'a2',
        vehicleId: 'v1',
        reason: AlertReason.lightsDoor,
        lotName: 'Blue Area Plaza Parking',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        status: AlertStatus.acknowledged,
        reply: QuickReply.coming5,
      ),
      AlertModel(
        id: 'a3',
        vehicleId: 'v2',
        reason: AlertReason.extraSpace,
        lotName: 'F-7 Markaz',
        scannerType: ScannerType.police,
        createdAt: now.subtract(const Duration(days: 4)),
        status: AlertStatus.acknowledged,
        reply: QuickReply.coming15,
      ),
    ]);
  }

  Vehicle _find(String id) =>
      _vehicles.firstWhereOrNull((v) => v.id == id) ?? (throw const ApiException('err_not_found'));

  void _put(Vehicle v) => _vehicles[_vehicles.indexWhere((x) => x.id == v.id)] = v;

  // ------------------------------------------------------------------ auth

  @override
  Future<void> requestOtp(String phone) => _latency(700);

  @override
  Future<AuthResult> verifyOtp(String phone, String code) async {
    await _latency(600);
    if (code != '123456') throw const ApiException('err_otp_invalid');
    _session = 'mock-session-${_token()}';
    _role = UserRole.owner;
    _officerId = null;
    if (phone.endsWith('3000000001')) {
      _role = UserRole.police;
      _officerId = 'ICT-PD-1042';
    } else if (phone.endsWith('3000000002')) {
      _role = UserRole.lotAdmin;
    }
    return _account();
  }

  AuthResult _account() =>
      AuthResult(session: _session, role: _role, pendingRole: _pendingRole, officerId: _officerId);

  @override
  Future<AuthResult> refreshAccount() async {
    await _latency(300);
    return _account();
  }

  @override
  Future<void> applyForRole({required UserRole role, String? badgeId, String? station, String? lotName}) async {
    await _latency(600);
    _pendingRole = role; // stays pending until a platform admin approves it
  }

  // -------------------------------------------------------------- vehicles

  @override
  Future<List<Vehicle>> getVehicles() async {
    await _latency();
    return List.unmodifiable(_vehicles);
  }

  @override
  Future<Vehicle> addVehicle({
    required String plate,
    required String make,
    required String model,
    required String color,
    String? photoPath,
  }) async {
    await _latency(600);
    if (_vehicles.length >= 3) throw const ApiException('err_max_vehicles');
    String norm(String p) => p.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    if (_vehicles.any((v) => norm(v.plate) == norm(plate))) {
      throw const ApiException('err_plate_taken'); // FR-7: flagged for review server-side
    }
    final v = Vehicle(
      id: 'v${DateTime.now().millisecondsSinceEpoch}',
      plate: plate.toUpperCase().trim(),
      make: make.trim(),
      model: model.trim(),
      color: color.trim(),
      qr: _newQr(),
      photoUrl: photoPath,
    );
    _vehicles.add(v);
    return v;
  }

  @override
  Future<Vehicle> regenerateQr(String vehicleId) async {
    await _latency();
    final v = _find(vehicleId).copyWith(qr: _newQr(), status: VehicleStatus.active);
    _put(v);
    return v;
  }

  @override
  Future<Vehicle> setVehicleActive(String vehicleId, bool active) async {
    await _latency();
    final v = _find(vehicleId).copyWith(status: active ? VehicleStatus.active : VehicleStatus.inactive);
    _put(v);
    return v;
  }

  @override
  Future<void> removeVehicle(String vehicleId) async {
    await _latency();
    _vehicles.removeWhere((v) => v.id == vehicleId);
  }

  @override
  Future<void> sendTestAlert(String vehicleId) async {
    await _latency();
    Future.delayed(const Duration(seconds: 2), () {
      _deliver(AlertModel(
        id: 'a${DateTime.now().millisecondsSinceEpoch}',
        vehicleId: vehicleId,
        reason: AlertReason.other,
        note: 'Test alert: your sticker works.',
        lotName: 'Test',
        createdAt: DateTime.now(),
      ));
    });
  }

  // ---------------------------------------------------------------- alerts

  bool get _inQuietHours {
    if (!_prefs.quietHours) return false;
    final n = DateTime.now();
    final m = n.hour * 60 + n.minute;
    final s = _prefs.quietStartMin, e = _prefs.quietEndMin;
    return s <= e ? (m >= s && m < e) : (m >= s || m < e);
  }

  /// Server-side delivery rules: quiet hours hold back push for ordinary
  /// alerts (FR-13); emergency and police always get through. Urgent alerts
  /// start the 2/5/10 min re-notification chain (FR-28).
  void _deliver(AlertModel a) {
    _alerts.insert(0, a);
    final alwaysDeliver = a.reason == AlertReason.emergency || a.isPolice;
    if (!_inQuietHours || alwaysDeliver) _incoming.add(a);
    _scheduleEscalation(a, urgent: alwaysDeliver);
  }

  void _scheduleEscalation(AlertModel a, {required bool urgent}) {
    final timers = <Timer>[];
    bool unanswered(int i) => i != -1 && _alerts[i].reply == null;

    if (urgent) {
      const steps = [2, 5, 10];
      for (var n = 0; n < steps.length; n++) {
        timers.add(Timer(_min(steps[n]), () {
          final i = _alerts.indexWhere((x) => x.id == a.id);
          if (!unanswered(i)) return;
          final u = _alerts[i].copyWith(escalationLevel: n + 1);
          _alerts[i] = u;
          _incoming.add(u); // re-notify
        }));
      }
    }
    if (_prefs.hasSecondary) {
      final wait = urgent ? 10 : _prefs.secondaryDelayMin;
      timers.add(Timer(_min(wait) + const Duration(milliseconds: 50), () {
        final i = _alerts.indexWhere((x) => x.id == a.id);
        if (!unanswered(i)) return;
        final u = _alerts[i].copyWith(secondaryNotified: true);
        _alerts[i] = u;
        _incoming.add(u); // real server: SMS + push to the backup contact
      }));
    }
    _timers[a.id] = timers;
  }

  void _cancelTimers(String alertId) {
    for (final t in _timers.remove(alertId) ?? <Timer>[]) {
      t.cancel();
    }
  }

  @override
  Future<List<AlertModel>> getAlerts({String? vehicleId, int? limit}) async {
    await _latency();
    var list = _alerts.where((a) => vehicleId == null || a.vehicleId == vehicleId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (limit != null && list.length > limit) list = list.sublist(0, limit);
    return list;
  }

  void _updateAlert(String id, AlertModel Function(AlertModel) fn) {
    final i = _alerts.indexWhere((a) => a.id == id);
    if (i != -1) _alerts[i] = fn(_alerts[i]);
  }

  @override
  Future<void> markSeen(String alertId) async {
    final a = _alerts.firstWhereOrNull((x) => x.id == alertId);
    if (a == null || !a.isNew) return;
    _updateAlert(alertId, (x) => x.copyWith(status: AlertStatus.seen));
    if (a.reportId != null) _addTimeline(a.reportId!, TimelineType.ownerSeen);
  }

  @override
  Future<void> sendReply(String alertId, QuickReply reply) async {
    await _latency();
    _updateAlert(
      alertId,
      (a) => a.copyWith(reply: reply, status: AlertStatus.acknowledged, respondedAt: DateTime.now()),
    );
    _cancelTimers(alertId);
    final reportId = _alerts.firstWhereOrNull((a) => a.id == alertId)?.reportId;
    if (reportId == null) return;
    _updateReport(reportId, (r) {
      final events = [...r.timeline, TimelineEvent(TimelineType.ownerResponded, DateTime.now(), reply.name)];
      if (reply == QuickReply.moved) {
        // FR: owner moves the car -> case closes with no penalty.
        events.add(TimelineEvent(TimelineType.resolved, DateTime.now()));
        return r.copyWith(status: CaseStatus.resolved, timeline: events, ownerReply: reply, outcome: 'moved');
      }
      return r.copyWith(status: CaseStatus.ownerResponded, timeline: events, ownerReply: reply);
    });
  }

  @override
  Stream<AlertModel> get incomingAlerts => _incoming.stream;

  // ----------------------------------------------------------- preferences

  @override
  Future<ContactPreferences> getPreferences() async {
    await _latency(200);
    return _prefs;
  }

  @override
  Future<void> savePreferences(ContactPreferences prefs) async => _prefs = prefs;

  @override
  Future<void> blockScanner(String alertId) async {
    await _latency();
    final a = _alerts.firstWhereOrNull((x) => x.id == alertId);
    if (a == null || a.isPolice) throw const ApiException('err_not_found');
    final tag = (alertId.hashCode & 0xFFFF).toRadixString(16).toUpperCase().padLeft(4, '0');
    if (_blocked.any((b) => b.id == tag)) return;
    _blocked.add(BlockedScanner(id: tag, label: '#$tag', blockedAt: DateTime.now()));
  }

  @override
  Future<List<BlockedScanner>> getBlockedScanners() async {
    await _latency(200);
    return List.unmodifiable(_blocked);
  }

  @override
  Future<void> unblockScanner(String id) async {
    await _latency(200);
    _blocked.removeWhere((b) => b.id == id);
  }

  // ---------------------------------------------------------------- police

  Vehicle? _vehicleByKey(String raw) {
    final key = raw.trim();
    return _vehicles.firstWhereOrNull((v) =>
        v.isActive && (v.qr!.token == key || v.qr!.shortCode == key.toUpperCase()));
  }

  @override
  Future<ScanLookup?> lookupToken(String tokenOrCode) async {
    await _latency(300);
    final v = _vehicleByKey(tokenOrCode);
    if (v == null) return null;
    return ScanLookup(vehicleRef: _ref(v.id), make: v.make, color: v.color, plateTail: v.plateTail);
  }

  @override
  Future<PoliceReport> submitReport({
    required String token,
    required PoliceReason reason,
    required List<String> photos,
    required int deadlineMinutes,
    double? lat,
    double? lng,
    String? locationNote,
  }) async {
    await _latency(600);
    final v = _vehicleByKey(token) ?? (throw const ApiException('err_code_invalid'));
    final now = DateTime.now();
    final id = 'r${now.millisecondsSinceEpoch}';
    final deadline = now.add(_min(deadlineMinutes));
    final report = PoliceReport(
      id: id,
      officerId: _officerId ?? 'ICT-PD-1042',
      vehicleRef: _ref(v.id),
      make: v.make,
      color: v.color,
      plateTail: v.plateTail,
      reason: reason,
      photos: photos.take(3).toList(),
      lat: lat,
      lng: lng,
      locationNote: locationNote,
      createdAt: now,
      deadlineAt: deadline,
      deadlineMinutes: deadlineMinutes,
      status: CaseStatus.ownerNotified,
      timeline: [
        TimelineEvent(TimelineType.reported, now),
        TimelineEvent(TimelineType.ownerNotified, now),
      ],
    );
    _reports.insert(0, report);
    final alertId = 'a$id';
    _reportAlert[id] = alertId;
    _deliver(AlertModel(
      id: alertId,
      vehicleId: v.id,
      reason: reason.asAlertReason,
      createdAt: now,
      lotName: locationNote,
      photoUrl: photos.isEmpty ? null : photos.first,
      scannerType: ScannerType.police,
      deadlineAt: deadline,
      reportId: id,
    ));
    return report;
  }

  void _updateReport(String id, PoliceReport Function(PoliceReport) fn) {
    final i = _reports.indexWhere((r) => r.id == id);
    if (i != -1) _reports[i] = fn(_reports[i]);
  }

  void _addTimeline(String reportId, TimelineType type, [String? note]) => _updateReport(
        reportId,
        (r) => r.copyWith(timeline: [...r.timeline, TimelineEvent(type, DateTime.now(), note)]),
      );

  @override
  Future<List<PoliceReport>> getReports() async {
    await _latency(200);
    return List.unmodifiable(_reports);
  }

  @override
  Future<PoliceReport> escalateReport(String reportId, Escalation how) async {
    await _latency();
    final r = _reports.firstWhereOrNull((x) => x.id == reportId) ?? (throw const ApiException('err_not_found'));
    if (!r.isOpen) throw const ApiException('err_case_closed');
    if (DateTime.now().isBefore(r.deadlineAt)) throw const ApiException('err_deadline_pending');
    _updateReport(
      reportId,
      (x) => x.copyWith(
        status: CaseStatus.escalated,
        outcome: how.name,
        timeline: [...x.timeline, TimelineEvent(TimelineType.escalated, DateTime.now(), how.name)],
      ),
    );
    return _reports.firstWhere((x) => x.id == reportId);
  }

  // ------------------------------------------------------------------- lot

  @override
  Future<ParkingLot?> getMyLot() async {
    await _latency(300);
    return _lot;
  }

  @override
  Future<ParkingLot> registerLot({required String name, required String address}) async {
    await _latency(600);
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final code = 'LOT-${List.generate(4, (_) => chars[_rng.nextInt(chars.length)]).join()}';
    return _lot = ParkingLot(id: 'lot1', name: name.trim(), address: address.trim(), code: code);
  }

  /// Sample data. Real backend: aggregate ScanEvents by lot_id (FR-40).
  @override
  Future<LotDashboard> getLotDashboard(int days) async {
    await _latency();
    final rng = Random(days * 7);
    final t = DateTime.now();
    final today = DateTime(t.year, t.month, t.day);
    final pool = List.generate(8, (i) => _ref('sample$i'));
    final byDay = <DayCount>[];
    final byReason = <AlertReason, int>{};
    final incidents = <LotIncident>[];
    final perVehicle = <String, int>{};
    final byHour = List<int>.filled(24, 0);
    var n = 0;
    for (var i = days - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final count = rng.nextInt(7);
      byDay.add(DayCount(day, count));
      for (var k = 0; k < count; k++) {
        final reason = AlertReason.values[rng.nextInt(AlertReason.values.length)];
        final ref = pool[rng.nextInt(pool.length)];
        byReason[reason] = (byReason[reason] ?? 0) + 1;
        perVehicle[ref] = (perVehicle[ref] ?? 0) + 1;
        final hour = 8 + rng.nextInt(10);
        byHour[hour]++;
        incidents.add(LotIncident(
          id: 'i${n++}',
          reason: reason,
          at: day.add(Duration(hours: hour, minutes: rng.nextInt(60))),
          vehicleRef: ref,
          resolved: rng.nextBool(),
        ));
      }
    }
    incidents.sort((a, b) => b.at.compareTo(a.at));
    final repeat = perVehicle.entries.where((e) => e.value >= 2).map((e) => RepeatVehicle(e.key, e.value)).toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    return LotDashboard(
      byDay: byDay,
      byReason: byReason,
      repeat: repeat.take(5).toList(),
      incidents: incidents.take(30).toList(),
      byHour: byHour,
    );
  }

  // ------------------------------------------------------- Phase 3: permits

  final _permits = <Permit>[];

  @override
  Future<List<Permit>> getLotPermits() async {
    await _latency(300);
    return _permits.where((p) => p.lotId == _lot?.id).toList();
  }

  @override
  Future<Permit> issuePermit({required String label, required PermitType type, required int validDays}) async {
    await _latency(500);
    final lot = _lot ?? (throw const ApiException('err_no_lot'));
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String part() => List.generate(4, (_) => chars[_rng.nextInt(chars.length)]).join();
    final now = DateTime.now();
    final p = Permit(
      id: 'p${now.millisecondsSinceEpoch}',
      lotId: lot.id,
      lotName: lot.name,
      label: label.trim(),
      type: type,
      validFrom: now,
      validUntil: now.add(Duration(days: validDays)),
      code: 'PRM-${part()}-${part()}',
      status: PermitStatus.invited,
    );
    _permits.insert(0, p);
    return p;
  }

  void _putPermit(Permit p) => _permits[_permits.indexWhere((x) => x.id == p.id)] = p;

  @override
  Future<void> revokePermit(String permitId) async {
    await _latency(300);
    final p = _permits.firstWhereOrNull((x) => x.id == permitId);
    if (p != null) _putPermit(p.copyWith(status: PermitStatus.revoked));
  }

  @override
  Future<List<Permit>> getMyPermits() async {
    await _latency(300);
    final ids = _vehicles.map((v) => v.id).toSet();
    return _permits.where((p) => p.vehicleId != null && ids.contains(p.vehicleId)).toList();
  }

  @override
  Future<Permit> redeemPermit({required String code, required String vehicleId}) async {
    await _latency(500);
    final v = _find(vehicleId);
    final p = _permits.firstWhereOrNull((x) => x.code == code.trim().toUpperCase());
    if (p == null || p.effective != PermitStatus.invited) throw const ApiException('err_permit_code');
    final active = p.copyWith(status: PermitStatus.active, vehicleId: v.id, vehicleRef: _ref(v.id));
    _putPermit(active);
    return active;
  }

  @override
  Future<PermitCheckResult> checkPermit(String tokenOrCode) async {
    await _latency(300);
    final v = _vehicleByKey(tokenOrCode) ?? (throw const ApiException('err_code_invalid'));
    final lot = _lot ?? (throw const ApiException('err_no_lot'));
    final mine = _permits.where((p) => p.lotId == lot.id && p.vehicleId == v.id).toList();
    final check = mine.any((p) => p.isValidNow)
        ? PermitCheck.authorized
        : mine.any((p) => p.effective == PermitStatus.expired)
            ? PermitCheck.expired
            : PermitCheck.notAuthorized;
    return PermitCheckResult(
      check: check,
      vehicleRef: _ref(v.id),
      make: v.make,
      color: v.color,
      plateTail: v.plateTail,
      permitLabel: mine.firstOrNull?.label,
    );
  }

  // ----------------------------------------------------- Phase 3: analytics

  /// Sample data. Real backend: aggregate cases + scan events by area (k-anonymity applies).
  @override
  Future<HotspotReport> getHotspots(int days) async {
    await _latency();
    final rng = Random(days * 13);
    const areas = [
      'Centaurus Mall, Jinnah Ave',
      'Blue Area Plaza',
      'F-7 Markaz',
      'Aabpara Market',
      'G-9 Markaz',
      'Sitara Market, G-7',
      'Saddar, Rawalpindi',
    ];
    final spots = [
      for (final a in areas)
        Hotspot(
          name: a,
          incidents: (5 + rng.nextInt(40)) * days ~/ 7,
          topReason: AlertReason.values[rng.nextInt(AlertReason.values.length)],
          avgResponseMin: 3 + rng.nextDouble() * 12,
          towRate: rng.nextDouble() * 0.4,
          resolvedRate: 0.5 + rng.nextDouble() * 0.45,
        ),
    ]..sort((a, b) => b.incidents.compareTo(a.incidents));
    final byHour = List.generate(24, (h) => (h >= 8 && h <= 19) ? 5 + rng.nextInt(40) : rng.nextInt(6));
    return HotspotReport(days: days, hotspots: spots, byHour: byHour);
  }
}
