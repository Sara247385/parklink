enum AlertReason {
  blocking, extraSpace, lightsDoor, accident, suspicious, emergency, other;
}

extension AlertReasonX on AlertReason {
  String get trKey => 'reason_$name';
  bool get isUrgent =>
      this == AlertReason.emergency || this == AlertReason.accident || this == AlertReason.suspicious;
}

/// `moved` is offered only for police reports ("I've moved my car" closes the case).
enum QuickReply { coming5, coming15, callMe, notMyCar, moved }

extension QuickReplyX on QuickReply {
  String get trKey => 'reply_$name';
  int? get etaMinutes => switch (this) {
        QuickReply.coming5 => 5,
        QuickReply.coming15 => 15,
        _ => null,
      };
}

enum ScannerType { guest, police }

enum AlertStatus { sent, delivered, seen, acknowledged }

/// One scan event + the alert delivered to the owner (ScanEvent/Alert/
/// OwnerResponse in the PRD data model, flattened for the client).
/// The scanner's phone number is never part of this model (FR-32).
class AlertModel {
  const AlertModel({
    required this.id,
    required this.vehicleId,
    required this.reason,
    required this.createdAt,
    this.note,
    this.photoUrl,
    this.lotName,
    this.scannerType = ScannerType.guest,
    this.status = AlertStatus.delivered,
    this.reply,
    this.respondedAt,
    this.deadlineAt,
    this.reportId,
    this.escalationLevel = 0,
    this.secondaryNotified = false,
  });

  final String id;
  final String vehicleId;
  final AlertReason reason;
  final DateTime createdAt;
  final String? note;
  final String? photoUrl;
  final String? lotName;
  final ScannerType scannerType;
  final AlertStatus status;
  final QuickReply? reply;
  final DateTime? respondedAt;

  /// Police reports only: move the car before this time (FR-36).
  final DateTime? deadlineAt;
  final String? reportId;

  /// Re-notifications sent so far (0-3 at 2, 5, 10 min, FR-28).
  final int escalationLevel;
  final bool secondaryNotified;

  bool get isUrgent => reason.isUrgent || scannerType == ScannerType.police;
  bool get isPolice => scannerType == ScannerType.police;
  bool get isNew => status != AlertStatus.seen && status != AlertStatus.acknowledged;

  AlertModel copyWith({
    AlertStatus? status,
    QuickReply? reply,
    DateTime? respondedAt,
    int? escalationLevel,
    bool? secondaryNotified,
  }) =>
      AlertModel(
        id: id,
        vehicleId: vehicleId,
        reason: reason,
        createdAt: createdAt,
        note: note,
        photoUrl: photoUrl,
        lotName: lotName,
        scannerType: scannerType,
        status: status ?? this.status,
        reply: reply ?? this.reply,
        respondedAt: respondedAt ?? this.respondedAt,
        deadlineAt: deadlineAt,
        reportId: reportId,
        escalationLevel: escalationLevel ?? this.escalationLevel,
        secondaryNotified: secondaryNotified ?? this.secondaryNotified,
      );

  factory AlertModel.fromJson(Map<String, dynamic> j) => AlertModel(
        id: j['id'] as String,
        vehicleId: j['vehicle_id'] as String,
        reason: AlertReason.values.byName(j['reason'] as String),
        createdAt: DateTime.parse(j['created_at'] as String),
        note: j['note'] as String?,
        photoUrl: j['photo_url'] as String?,
        lotName: j['lot_name'] as String?,
        scannerType: ScannerType.values.byName(j['scanner_type'] as String? ?? 'guest'),
        status: AlertStatus.values.byName(j['status'] as String? ?? 'delivered'),
        reply: j['reply'] == null ? null : QuickReply.values.byName(j['reply'] as String),
        respondedAt: j['responded_at'] == null ? null : DateTime.parse(j['responded_at'] as String),
        deadlineAt: j['deadline_at'] == null ? null : DateTime.parse(j['deadline_at'] as String),
        reportId: j['report_id'] as String?,
        escalationLevel: j['escalation_level'] as int? ?? 0,
        secondaryNotified: j['secondary_notified'] as bool? ?? false,
      );
}
