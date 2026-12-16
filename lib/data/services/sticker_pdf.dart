import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/vehicle.dart';

/// Print-ready windshield sticker (FR-10): QR, short code, EN + UR text.
/// Contains no plate, name or phone number.
abstract class StickerPdf {
  static Future<Uint8List> build(Vehicle v, {required int sizeCm}) async {
    final qr = v.qr!;
    pw.Font? urdu;
    try {
      // Bundle the font as an asset for offline reprints (NFR: offline tolerance).
      urdu = await PdfGoogleFonts.notoNaskhArabicRegular();
    } catch (_) {}

    final w = sizeCm * PdfPageFormat.cm;
    final small = w / 22;
    final doc = pw.Document(title: 'ParkLink sticker');
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat(w, w * 1.45, marginAll: w * 0.06),
      build: (_) => pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: [
          pw.Container(height: small * 0.6, color: PdfColor.fromHex('#F2B705')),
          pw.SizedBox(height: small),
          pw.Text('ParkLink', style: pw.TextStyle(fontSize: small * 2, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: small * 0.6),
          pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: qr.scanUrl, width: w * 0.72, height: w * 0.72),
          pw.SizedBox(height: small * 0.6),
          pw.Text(qr.shortCode, style: pw.TextStyle(fontSize: small * 1.4, letterSpacing: 3)),
          pw.SizedBox(height: small * 0.6),
          pw.Text('Scan to reach the owner. Your number stays private.',
              textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: small)),
          if (urdu != null)
            pw.Text('مالک سے رابطے کے لیے اسکین کریں۔ آپ کا نمبر ظاہر نہیں ہوگا۔',
                textAlign: pw.TextAlign.center,
                textDirection: pw.TextDirection.rtl,
                style: pw.TextStyle(font: urdu, fontSize: small)),
        ],
      ),
    ));
    return doc.save();
  }
}
