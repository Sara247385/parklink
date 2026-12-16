import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/police_report.dart';

/// Exportable case timeline (FR-37). Contains anonymous vehicle ID only,
/// never owner identity (FR-38).
abstract class CasePdf {
  static const _reason = {
    PoliceReason.obstruction: 'Obstruction',
    PoliceReason.wrongParking: 'Wrong parking',
    PoliceReason.securityConcern: 'Security concern',
  };
  static const _event = {
    TimelineType.reported: 'Report filed',
    TimelineType.ownerNotified: 'Owner alerted',
    TimelineType.ownerSeen: 'Owner opened the alert',
    TimelineType.ownerResponded: 'Owner responded',
    TimelineType.resolved: 'Resolved, no penalty',
    TimelineType.escalated: 'Escalated',
  };

  static Future<Uint8List> build(PoliceReport r) async {
    final f = DateFormat('d MMM yyyy, HH:mm:ss');
    final doc = pw.Document(title: 'ParkLink case ${r.id}');
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (_) => [
        pw.Text('ParkLink case report', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          cellAlignment: pw.Alignment.centerLeft,
          headerCount: 0,
          data: [
            ['Case ID', r.id],
            ['Officer ID', r.officerId],
            ['Vehicle ID', '${r.vehicleRef} (${r.color} ${r.make}, plate ends ${r.plateTail})'],
            ['Reason', _reason[r.reason]!],
            ['Filed', f.format(r.createdAt)],
            ['Owner deadline', '${f.format(r.deadlineAt)} (${r.deadlineMinutes} min)'],
            ['Location', [
              if (r.locationNote != null) r.locationNote!,
              if (r.lat != null) '${r.lat!.toStringAsFixed(5)}, ${r.lng!.toStringAsFixed(5)}',
            ].join(' | ')],
            ['Photos attached', '${r.photos.length}'],
            ['Outcome', r.outcome ?? 'open'],
          ],
        ),
        pw.SizedBox(height: 18),
        pw.Text('Timeline', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headers: ['Time', 'Event', 'Detail'],
          cellAlignment: pw.Alignment.centerLeft,
          data: [for (final e in r.timeline) [f.format(e.at), _event[e.type]!, e.note ?? '']],
        ),
        pw.SizedBox(height: 18),
        pw.Text(
          'Owner identity is not part of this record. Release follows the formal legal process agreed with the authority.',
          style: const pw.TextStyle(fontSize: 9),
        ),
      ],
    ));
    return doc.save();
  }
}
