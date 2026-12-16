import 'alert_model.dart';

enum PoliceReason { obstruction, wrongParking, securityConcern }

extension PoliceReasonX on PoliceReason {
  String get trKey => 'preason_$name';

  /// How the owner's alert is categorised.
  AlertReason get asAlertReason => switch (this) {
        PoliceReason.obstruction => AlertReason.blocking,
        PoliceReason.wrongParking => AlertReason.extraSpace,
        PoliceReason.securityConcern => AlertReason.suspicious,
      };
}

enum CaseStatus { reported, ownerNotified, ownerResponded, resolved, escalated }

enum TimelineType { reported, ownerNotified, ownerSeen, ownerResponded, resolved, escalated }

enum Escalation { challan, tow }

class TimelineEvent {
  const TimelineEvent(this.type, this.at, [this.note]);
  final TimelineType type;
  final DateTime at;
  final String? note;
  String get trKey => 'tl_${type.name}';
}

/// What a police officer may see about a scanned vehicle: never the owner.
class ScanLookup {
  const ScanLookup({required this.vehicleRef, required this.make, required this.color, required this.plateTail});
  final String vehicleRef; // anonymous vehicle ID
  final String make;
  final String color;
  final String plateTail;
}

class PoliceReport {
  const PoliceReport({
    required this.id,
    required this.officerId,
    required this.vehicleRef,
    required this.make,
    required this.color,
    required this.plateTail,
    required this.reason,
    required this.createdAt,
    required this.deadlineAt,
    required this.deadlineMinutes,
    required this.status,
    required this.timeline,
    this.photos = const [],
    this.lat,
    this.lng,
    this.locationNote,
    this.ownerReply,
    this.outcome,
  });

  final String id;
  final String officerId;
  final String vehicleRef;
  final String make;
  final String color;
  final String plateTail;
  final PoliceReason reason;
  final DateTime createdAt;
  final DateTime deadlineAt;
  final int deadlineMinutes;
  final CaseStatus status;
  final List<TimelineEvent> timeline;
  final List<String> photos; // up to 3 (FR-35)
  final double? lat;
  final double? lng;
  final String? locationNote;
  final QuickReply? ownerReply;
  final String? outcome; // moved | challan | tow

  bool get isOpen => status != CaseStatus.resolved && status != CaseStatus.escalated;
  bool get isOverdue => isOpen && DateTime.now().isAfter(deadlineAt);

  PoliceReport copyWith({
    CaseStatus? status,
    List<TimelineEvent>? timeline,
    QuickReply? ownerReply,
    String? outcome,
  }) =>
      PoliceReport(
        id: id,
        officerId: officerId,
        vehicleRef: vehicleRef,
        make: make,
        color: color,
        plateTail: plateTail,
        reason: reason,
        createdAt: createdAt,
        deadlineAt: deadlineAt,
        deadlineMinutes: deadlineMinutes,
        status: status ?? this.status,
        timeline: timeline ?? this.timeline,
        photos: photos,
        lat: lat,
        lng: lng,
        locationNote: locationNote,
        ownerReply: ownerReply ?? this.ownerReply,
        outcome: outcome ?? this.outcome,
      );
}
