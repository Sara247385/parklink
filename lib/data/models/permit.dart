enum PermitType { staff, visitor, resident }

enum PermitStatus { invited, active, expired, revoked }

/// Digital parking permit issued by a lot admin (FR-41).
/// Flow: lot admin issues an invite code -> owner redeems it with one of their
/// vehicles -> the lot sees only an anonymous vehicle ID, never the owner.
class Permit {
  const Permit({
    required this.id,
    required this.lotId,
    required this.lotName,
    required this.label,
    required this.type,
    required this.validFrom,
    required this.validUntil,
    required this.code,
    required this.status,
    this.vehicleRef,
    this.vehicleId,
  });

  final String id;
  final String lotId;
  final String lotName;
  final String label; // lot admin's own note, e.g. "Accounts team"
  final PermitType type;
  final DateTime validFrom;
  final DateTime validUntil;
  final String code;
  final PermitStatus status;
  final String? vehicleRef; // anonymous ID shown to the lot
  final String? vehicleId; // only meaningful on the owner's side

  PermitStatus get effective =>
      (status == PermitStatus.active || status == PermitStatus.invited) && DateTime.now().isAfter(validUntil)
          ? PermitStatus.expired
          : status;

  bool get isValidNow => effective == PermitStatus.active && !DateTime.now().isBefore(validFrom);

  Permit copyWith({PermitStatus? status, String? vehicleRef, String? vehicleId}) => Permit(
        id: id,
        lotId: lotId,
        lotName: lotName,
        label: label,
        type: type,
        validFrom: validFrom,
        validUntil: validUntil,
        code: code,
        status: status ?? this.status,
        vehicleRef: vehicleRef ?? this.vehicleRef,
        vehicleId: vehicleId ?? this.vehicleId,
      );
}

enum PermitCheck { authorized, expired, notAuthorized }

class PermitCheckResult {
  const PermitCheckResult({
    required this.check,
    required this.vehicleRef,
    required this.make,
    required this.color,
    required this.plateTail,
    this.permitLabel,
  });
  final PermitCheck check;
  final String vehicleRef;
  final String make;
  final String color;
  final String plateTail;
  final String? permitLabel;
}
