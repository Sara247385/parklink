/// FR-12 / FR-13 / FR-14. Quiet hours are minutes since midnight.
/// Emergency and police alerts ignore quiet hours (enforced server-side).
class ContactPreferences {
  const ContactPreferences({
    this.push = true,
    this.sms = true,
    this.maskedCall = true,
    this.quietHours = false,
    this.quietStartMin = 23 * 60,
    this.quietEndMin = 6 * 60,
    this.secondaryName = '',
    this.secondaryPhone = '',
    this.secondaryDelayMin = 10,
  });

  final bool push;
  final bool sms;
  final bool maskedCall;
  final bool quietHours;
  final int quietStartMin;
  final int quietEndMin;
  final String secondaryName;
  final String secondaryPhone;
  final int secondaryDelayMin;

  bool get hasSecondary => secondaryPhone.isNotEmpty;

  ContactPreferences copyWith({
    bool? push,
    bool? sms,
    bool? maskedCall,
    bool? quietHours,
    int? quietStartMin,
    int? quietEndMin,
    String? secondaryName,
    String? secondaryPhone,
    int? secondaryDelayMin,
  }) =>
      ContactPreferences(
        push: push ?? this.push,
        sms: sms ?? this.sms,
        maskedCall: maskedCall ?? this.maskedCall,
        quietHours: quietHours ?? this.quietHours,
        quietStartMin: quietStartMin ?? this.quietStartMin,
        quietEndMin: quietEndMin ?? this.quietEndMin,
        secondaryName: secondaryName ?? this.secondaryName,
        secondaryPhone: secondaryPhone ?? this.secondaryPhone,
        secondaryDelayMin: secondaryDelayMin ?? this.secondaryDelayMin,
      );

  factory ContactPreferences.fromJson(Map<String, dynamic> j) => ContactPreferences(
        push: j['push'] as bool? ?? true,
        sms: j['sms'] as bool? ?? true,
        maskedCall: j['call'] as bool? ?? true,
        quietHours: j['quiet_hours'] as bool? ?? false,
        quietStartMin: j['quiet_start'] as int? ?? 23 * 60,
        quietEndMin: j['quiet_end'] as int? ?? 6 * 60,
        secondaryName: j['secondary_name'] as String? ?? '',
        secondaryPhone: j['secondary_phone'] as String? ?? '',
        secondaryDelayMin: j['secondary_delay'] as int? ?? 10,
      );

  Map<String, dynamic> toJson() => {
        'push': push,
        'sms': sms,
        'call': maskedCall,
        'quiet_hours': quietHours,
        'quiet_start': quietStartMin,
        'quiet_end': quietEndMin,
        'secondary_name': secondaryName,
        'secondary_phone': secondaryPhone,
        'secondary_delay': secondaryDelayMin,
      };
}

/// Anonymous: the owner never learns the scanner's number (FR-32).
class BlockedScanner {
  const BlockedScanner({required this.id, required this.label, required this.blockedAt});
  final String id;
  final String label;
  final DateTime blockedAt;
}
