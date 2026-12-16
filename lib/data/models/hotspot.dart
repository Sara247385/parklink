import 'alert_model.dart';

/// Aggregated, anonymous incident data for authorities and third parties.
class Hotspot {
  const Hotspot({
    required this.name,
    required this.incidents,
    required this.topReason,
    required this.avgResponseMin,
    required this.towRate,
    required this.resolvedRate,
  });
  final String name;
  final int incidents;
  final AlertReason topReason;
  final double avgResponseMin;
  final double towRate; // 0..1
  final double resolvedRate; // 0..1
}

class HotspotReport {
  const HotspotReport({required this.days, required this.hotspots, required this.byHour});
  final int days;
  final List<Hotspot> hotspots;
  final List<int> byHour; // 24 buckets

  String toCsv() {
    final b = StringBuffer('area,incidents,top_reason,avg_response_min,tow_rate,resolved_rate\n');
    for (final h in hotspots) {
      b.writeln('"${h.name}",${h.incidents},${h.topReason.name},${h.avgResponseMin.toStringAsFixed(1)},'
          '${h.towRate.toStringAsFixed(2)},${h.resolvedRate.toStringAsFixed(2)}');
    }
    return b.toString();
  }
}
