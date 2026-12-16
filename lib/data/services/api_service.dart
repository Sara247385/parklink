import '../models/alert_model.dart';
import '../models/auth_result.dart';
import '../models/contact_preferences.dart';
import '../models/hotspot.dart';
import '../models/parking_lot.dart';
import '../models/permit.dart';
import '../models/police_report.dart';
import '../models/vehicle.dart';

/// Error carrying a translation key, so views can show `e.message.tr`.
class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => 'ApiException($message)';
}

/// Backend contract. Implement with REST (dio/http) or Firebase and swap it
/// in InitialBinding. Token generation, OTP, rate limits, quiet-hour and
/// escalation timers, role checks and phone encryption belong on the server.
abstract class ApiService {
  // ---- Auth & accounts
  Future<void> requestOtp(String phone);
  Future<AuthResult> verifyOtp(String phone, String code);
  Future<AuthResult> refreshAccount();
  /// Police need a badge ID, lot admins a lot name. A platform admin approves manually (FR-5, FR-45).
  Future<void> applyForRole({required UserRole role, String? badgeId, String? station, String? lotName});

  // ---- Owner: vehicles + QR
  Future<List<Vehicle>> getVehicles();
  Future<Vehicle> addVehicle({
    required String plate,
    required String make,
    required String model,
    required String color,
    String? photoPath,
  });
  Future<Vehicle> regenerateQr(String vehicleId);
  Future<Vehicle> setVehicleActive(String vehicleId, bool active);
  Future<void> removeVehicle(String vehicleId);
  Future<void> sendTestAlert(String vehicleId);

  // ---- Owner: alerts
  Future<List<AlertModel>> getAlerts({String? vehicleId, int? limit});
  Future<void> markSeen(String alertId);
  Future<void> sendReply(String alertId, QuickReply reply);
  /// Real-time alerts and re-notifications (FCM / WebSocket). Broadcast stream.
  Stream<AlertModel> get incomingAlerts;

  // ---- Owner: preferences, backup contact, blocklist
  Future<ContactPreferences> getPreferences();
  Future<void> savePreferences(ContactPreferences prefs);
  /// Blocks the phone behind a guest alert without revealing it (FR-15).
  Future<void> blockScanner(String alertId);
  Future<List<BlockedScanner>> getBlockedScanners();
  Future<void> unblockScanner(String id);

  // ---- Police (FR-34..38)
  /// Accepts a QR token or the short code. Returns null if inactive or unknown.
  Future<ScanLookup?> lookupToken(String tokenOrCode);
  Future<PoliceReport> submitReport({
    required String token,
    required PoliceReason reason,
    required List<String> photos,
    required int deadlineMinutes,
    double? lat,
    double? lng,
    String? locationNote,
  });
  Future<List<PoliceReport>> getReports();
  Future<PoliceReport> escalateReport(String reportId, Escalation how);

  // ---- Lot admin (FR-39, FR-40)
  Future<ParkingLot?> getMyLot();
  Future<ParkingLot> registerLot({required String name, required String address});
  Future<LotDashboard> getLotDashboard(int days);

  // ---- Phase 3: digital permits (FR-41)
  Future<List<Permit>> getLotPermits();
  Future<Permit> issuePermit({required String label, required PermitType type, required int validDays});
  Future<void> revokePermit(String permitId);
  /// Attendant check: is this vehicle authorised for my lot right now?
  Future<PermitCheckResult> checkPermit(String tokenOrCode);
  /// Owner side.
  Future<List<Permit>> getMyPermits();
  Future<Permit> redeemPermit({required String code, required String vehicleId});

  // ---- Phase 3: analytics for authorities (aggregated, anonymous)
  Future<HotspotReport> getHotspots(int days);
}
