import 'dart:convert';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../data/jurisdictions.dart';
import '../models/lease_models.dart';

class PdfReportService {
  static Future<Uint8List> buildConditionReportPdf({
    required LeaseProperty property,
    required SealedCertificateRecord? certificate,
    required bool isPro,
  }) async {
    final doc = pw.Document(
      title: 'LeaseSeal Condition Report - ${property.address}',
      author: 'LeaseSeal Cryptographic Inspection Vault',
    );

    final rule = jurisdictionByCode(property.jurisdictionCode);
    final dateFmt = DateFormat('d MMM yyyy');
    final utcFmt = DateFormat('yyyy-MM-dd HH:mm:ss');
    final obsidian = PdfColor.fromHex('#0F172A');
    final waxRed = PdfColor.fromHex('#C84B31');
    final emerald = PdfColor.fromHex('#0F766E');
    final sand = PdfColor.fromHex('#E4DED2');
    final alabaster = PdfColor.fromHex('#F8F6F1');

    final manifestHash = certificate?.manifestHash ?? property.computeLocalManifestHash();
    final sealId = certificate?.sealId ?? 'UNSEALED-DRAFT';
    final verifyUrl = certificate?.verifyUrl ?? 'https://leaseseal-jono22.vercel.app';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        footer: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: sand, width: 0.8)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'LeaseSeal Evidence Dossier | $sealId${isPro ? '' : ' | Free Preview'}',
                style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
              ),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
              ),
            ],
          ),
        ),
        build: (context) => [
          // Editorial Cover Banner
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: obsidian,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'LEASESEAL OFFICIAL CONDITION REPORT',
                        style: pw.TextStyle(
                          color: PdfColor.fromHex('#5EEAD4'),
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      pw.SizedBox(height: 6),
                      pw.Text(
                        property.address,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      if (property.unitLabel.isNotEmpty)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(top: 2),
                          child: pw.Text(
                            property.unitLabel.replaceAll('·', '|'),
                            style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 11),
                          ),
                        ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        'Jurisdiction: ${rule.label} | ${rule.statute}',
                        style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 9.5),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(width: 14),
                pw.Container(
                  padding: const pw.EdgeInsets.all(6),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    children: [
                      pw.BarcodeWidget(
                        barcode: pw.Barcode.qrCode(),
                        data: verifyUrl,
                        width: 64,
                        height: 64,
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        sealId,
                        style: pw.TextStyle(
                          fontSize: 7,
                          fontWeight: pw.FontWeight.bold,
                          color: obsidian,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Key Lease & Seal Metadata
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: alabaster,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: sand),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    _metaCell('Tenant', property.tenantName),
                    _metaCell('Landlord / Agent', property.landlordOrAgentName),
                    _metaCell(
                      'Bond / Deposit',
                      '${rule.currencySymbol}${property.depositAmount.toStringAsFixed(0)} ${rule.currencyCode}',
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Row(
                  children: [
                    _metaCell(
                      'Lease Term',
                      '${dateFmt.format(property.leaseStartDate)} to ${dateFmt.format(property.leaseEndDate)}',
                    ),
                    _metaCell(
                      'Sealed UTC Time',
                      certificate != null
                          ? '${utcFmt.format(certificate.sealedAtUtc.toUtc())} UTC'
                          : 'Unsealed Local Draft',
                    ),
                    _metaCell(
                      'Statutory Return',
                      '${rule.returnDeadlineDays} days (${rule.tribunalName})',
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: sand),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'SHA-256 MANIFEST DIGEST: $manifestHash',
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          font: pw.Font.courierBold(),
                          color: emerald,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'VERIFY ONLINE: $verifyUrl',
                        style: pw.TextStyle(
                          fontSize: 7.5,
                          font: pw.Font.courier(),
                          color: obsidian,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Room-by-room sections
          for (final room in property.rooms) ...[
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: pw.BoxDecoration(
                color: obsidian,
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    room.name.toUpperCase(),
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  pw.Text(
                    '${room.items.length} checkpoints | ${room.defectCount} noted wear/defects',
                    style: const pw.TextStyle(color: PdfColors.grey300, fontSize: 8.5),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: sand, width: 0.6),
              columnWidths: {
                0: const pw.FlexColumnWidth(2.2),
                1: const pw.FlexColumnWidth(1.2),
                2: const pw.FlexColumnWidth(1.2),
                3: const pw.FlexColumnWidth(3.4),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: alabaster),
                  children: [
                    _th('Fixture / Surface'),
                    _th('Move-In'),
                    _th('Move-Out'),
                    _th('Documented Condition & Photo Fingerprint'),
                  ],
                ),
                for (final item in room.items)
                  pw.TableRow(
                    children: [
                      _td(item.name, bold: true),
                      _td(
                        item.moveInRating.label,
                        color: item.moveInRating == ConditionRating.damaged ? waxRed : obsidian,
                      ),
                      _td(
                        item.moveOutRating?.label ?? '-',
                        color: item.moveOutRating == ConditionRating.damaged ? waxRed : obsidian,
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(6),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            if (item.moveInNotes.isNotEmpty)
                              pw.Text(
                                'Entry: ${item.moveInNotes}',
                                style: const pw.TextStyle(fontSize: 8.5),
                              ),
                            if (item.moveOutNotes.isNotEmpty)
                              pw.Padding(
                                padding: const pw.EdgeInsets.only(top: 2),
                                child: pw.Text(
                                  'Exit: ${item.moveOutNotes}',
                                  style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey800),
                                ),
                              ),
                            if (item.moveInPhotoSha256 != null)
                              pw.Padding(
                                padding: const pw.EdgeInsets.only(top: 3),
                                child: pw.Text(
                                  'Photo SHA-256: ${item.moveInPhotoSha256!.substring(0, item.moveInPhotoSha256!.length.clamp(0, 20))}...',
                                  style: pw.TextStyle(
                                    fontSize: 7,
                                    font: pw.Font.courier(),
                                    color: emerald,
                                  ),
                                ),
                              ),
                            if (item.moveInPhotoBase64 != null &&
                                item.moveInPhotoBase64!.isNotEmpty)
                              _tryRenderThumbnail(item.moveInPhotoBase64!),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            pw.SizedBox(height: 12),
          ],

          // Signature & Statutory Attestation Block
          pw.SizedBox(height: 10),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: sand),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'ACKNOWLEDGMENT & DECLARATION',
                  style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: obsidian),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Both parties acknowledge that this report reflects the observed physical condition of ${property.address} on the recorded date(s). Independent verification is permanently available via the QR code above. Note: LeaseSeal is an independent documentation tool and does not constitute legal advice.',
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                ),
                pw.SizedBox(height: 22),
                pw.Row(
                  children: [
                    _sigLine('Tenant Signature (${property.tenantName})'),
                    pw.SizedBox(width: 24),
                    _sigLine('Landlord / Agent Signature (${property.landlordOrAgentName})'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _tryRenderThumbnail(String rawBase64) {
    try {
      final clean = rawBase64.replaceFirst(RegExp(r'^data:image/\w+;base64,'), '');
      final bytes = base64Decode(clean);
      return pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4),
        child: pw.Image(pw.MemoryImage(bytes), width: 72, height: 54, fit: pw.BoxFit.cover),
      );
    } catch (_) {
      return pw.SizedBox();
    }
  }

  static pw.Widget _metaCell(String label, String value) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label.toUpperCase(),
            style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 2),
          pw.Text(value, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _th(String text) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(
          text,
          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
        ),
      );

  static pw.Widget _td(String text, {bool bold = false, PdfColor? color}) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 8.5,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color ?? PdfColors.black,
          ),
        ),
      );

  static pw.Widget _sigLine(String caption) => pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(height: 1, color: PdfColors.grey500),
            pw.SizedBox(height: 4),
            pw.Text(caption, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          ],
        ),
      );
}
