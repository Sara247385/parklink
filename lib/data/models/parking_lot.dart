import 'alert_model.dart';

class ParkingLot {
  const ParkingLot({required this.id, required this.name, required this.address, required this.code});
  final String id;
  final String name;
  final String address;
  final String code; // lot code given to attendants (FR-39)
}

class DayCount {
  const DayCount(this.day, this.count);
  final DateTime day;
  final int count;
}

/// Repeat offenders are shown by anonymous vehicle ID only (FR-40).
class RepeatVehicle {
  const RepeatVehicle(this.ref, this.count);
  final String ref;
  final int count;
}

class LotIncident {
  const LotIncident({
    required this.id,
    required this.reason,
    required this.at,
    required this.vehicleRef,
    required this.resolved,
  });
  final String id;
  final AlertReason reason;
  final DateTime at;
  final String vehicleRef;
  final bool resolved;
}

class LotDashboard {
  const LotDashboard({
    required this.byDay,
    required this.byReason,
    required this.repeat,
    required this.incidents,
    required this.byHour,
  });
  final List<int> byHour; // incidents per hour of day (24 buckets)
  final List<DayCount> byDay;
  final Map<AlertReason, int> byReason;
  final List<RepeatVehicle> repeat;
  final List<LotIncident> incidents;
  int get total => byDay.fold(0, (a, d) => a + d.count);
}
