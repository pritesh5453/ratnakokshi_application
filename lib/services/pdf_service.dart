import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/diksharthi_model.dart';

enum PdfSource { api, local }

class PdfResult {
  final Uint8List bytes;
  final PdfSource source;
  final String filename;
  final File? file;

  PdfResult({
    required this.bytes,
    required this.source,
    required this.filename,
    this.file,
  });
}

class PdfServiceConstants {
  static const String apiBaseUrl = 'https://uat.ratnakukshi.org/api/diksharthi/pdf';
  static const Duration timeout = Duration(seconds: 30);
  static const List<String> validPdfContentTypes = [
    'application/pdf',
    'application/octet-stream',
  ];
}

class PdfService {
  static http.Client? _client;

  static http.Client get _httpClient {
    _client ??= http.Client();
    return _client!;
  }

  static void dispose() {
    _client?.close();
    _client = null;
  }

  static Future<PdfResult> downloadPdf({
    required BuildContext context,
    required String id,
    required String name,
    bool showLoading = true,
    bool generateFallbackOnFailure = true,
  }) async {
    if (showLoading) {
      _showLoadingDialog(context);
    }

    try {
      final response = await _fetchPdfFromApi(id);

      if (!context.mounted) {
        return _generateLocalFallback(id, name, context);
      }
      _hideLoadingDialog(context);

      if (response.statusCode == 200 && _isValidPdfResponse(response)) {
        return _handleApiSuccess(response, id, name, context);
      } else if (response.statusCode == 404 || response.statusCode >= 500) {
        if (generateFallbackOnFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Server PDF not available, generating locally...'),
              backgroundColor: Colors.orange,
            ),
          );
          return _generateLocalFallback(id, name, context);
        } else {
          throw PdfException('PDF not found on server', response.statusCode);
        }
      } else {
        throw PdfException(
          'Server error: ${response.statusCode}',
          response.statusCode,
        );
      }
    } catch (e) {
      if (!context.mounted) {
        return _generateLocalFallback(id, name, context);
      }
      _hideLoadingDialog(context);

      if (generateFallbackOnFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}. Generating locally...'),
            backgroundColor: Colors.orange,
          ),
        );
        return _generateLocalFallback(id, name, context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading PDF: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        rethrow;
      }
    }
  }

  static Future<http.Response> _fetchPdfFromApi(String id) async {
    return await _httpClient
        .get(
          Uri.parse('${PdfServiceConstants.apiBaseUrl}/$id'),
          headers: {
            'Accept': 'application/pdf',
            'Cache-Control': 'no-cache',
          },
        )
        .timeout(PdfServiceConstants.timeout);
  }

  static bool _isValidPdfResponse(http.Response response) {
    final contentType = response.headers['content-type']?.toLowerCase() ?? '';
    final isValidContentType = PdfServiceConstants.validPdfContentTypes
        .any((type) => contentType.contains(type));
    final hasPdfBytes = response.bodyBytes.isNotEmpty &&
        response.bodyBytes.length > 100 &&
        response.bodyBytes[0] == 0x25;

    return isValidContentType || hasPdfBytes;
  }

  static Future<PdfResult> _handleApiSuccess(
    http.Response response,
    String id,
    String name,
    BuildContext context,
  ) async {
    final pdfBytes = response.bodyBytes;
    final output = await getTemporaryDirectory();
    final sanitizedName = _sanitizeFilename(name);
    final filename = '${id}_${sanitizedName}.pdf';
    final file = File('${output.path}/$filename');

    await file.writeAsBytes(pdfBytes);

    if (!context.mounted) {
      return PdfResult(
        bytes: pdfBytes,
        source: PdfSource.api,
        filename: filename,
        file: file,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PDF downloaded successfully'),
        backgroundColor: Colors.green,
      ),
    );

    return PdfResult(
      bytes: pdfBytes,
      source: PdfSource.api,
      filename: filename,
      file: file,
    );
  }

  static Future<PdfResult> _generateLocalFallback(
    String id,
    String name,
    BuildContext context,
  ) async {
    final pdfBytes = await _generateLocalPdf(id, name);
    final output = await getTemporaryDirectory();
    final sanitizedName = _sanitizeFilename(name);
    final filename = '${id}_${sanitizedName}_local.pdf';
    final file = File('${output.path}/$filename');

    await file.writeAsBytes(pdfBytes);

    return PdfResult(
      bytes: pdfBytes,
      source: PdfSource.local,
      filename: filename,
      file: file,
    );
  }

  static Future<Uint8List> _generateLocalPdf(String id, String name) async {
    final pdf = pw.Document();
    final now = DateTime.now();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Center(
              child: pw.Text(
                'Diksharthi Profile',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Divider(),
            pw.SizedBox(height: 20),
            _buildPdfRow('ID', id),
            _buildPdfRow('Name', name),
            _buildPdfRow('Generated', _formatDate(now)),
            pw.SizedBox(height: 40),
            pw.Text(
              'This PDF was generated locally.',
              style: pw.TextStyle(
                fontSize: 12,
                color: PdfColors.grey600,
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Source: Ratnakushi Application',
              style: pw.TextStyle(
                fontSize: 10,
                color: PdfColors.grey400,
              ),
            ),
          ],
        ),
      ),
    );

    return await pdf.save();
  }

  static pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 80,
            child: pw.Text(
              '$label:',
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  static String _sanitizeFilename(String name) {
    return name
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
  }

  static void _showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Generating PDF...'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _hideLoadingDialog(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }

  static Future<void> openPdf(PdfResult pdfResult) async {
    if (pdfResult.file != null) {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfResult.bytes,
        name: pdfResult.filename,
      );
    }
  }

  static Future<void> sharePdf(PdfResult pdfResult) async {
    await Printing.sharePdf(
      bytes: pdfResult.bytes,
      filename: pdfResult.filename,
    );
  }

  static Future<void> printPdf(PdfResult pdfResult) async {
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfResult.bytes,
    );
  }

  static Future<void> savePdfToExternalStorage(
    PdfResult pdfResult, {
    String? customPath,
  }) async {
    final directory = customPath != null
        ? Directory(customPath)
        : await getExternalStorageDirectory();

    if (directory == null) {
      throw PdfException('Cannot access storage');
    }

    final file = File('${directory.path}/${pdfResult.filename}');
    await file.writeAsBytes(pdfResult.bytes);
  }

  static Future<Uint8List> generateDetailedPdf(Diksharthi diksharthi) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          child: pw.Text(
            'Generated on ${DateTime.now().toString().split('.')[0]}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey400),
          ),
        ),
        build: (context) => [
          pw.Center(
            child: pw.Text(
              'Diksharthi Profile',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                children: [
                  _buildTableCell('Field', isHeader: true),
                  _buildTableCell('Value', isHeader: true),
                ],
              ),
              _buildTableRow('ID', diksharthi.id),
              _buildTableRow('Name', diksharthi.name),
              _buildTableRow('Samudaay', diksharthi.sect),
              _buildTableRow('Pad', diksharthi.pad),
              _buildTableRow('Status', diksharthi.status),
            ],
          ),
          pw.SizedBox(height: 30),
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Certificate',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  'This is to certify that ${diksharthi.name} (ID: ${diksharthi.id}) '
                  'is a registered member of the Ratnakushi organization.',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return await pdf.save();
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? pw.FontWeight.bold : null,
        ),
      ),
    );
  }

  static pw.TableRow _buildTableRow(String field, String value) {
    return pw.TableRow(
      children: [
        _buildTableCell(field),
        _buildTableCell(value),
      ],
    );
  }
}

class PdfException implements Exception {
  final String message;
  final int? statusCode;

  PdfException(this.message, [this.statusCode]);

  @override
  String toString() => statusCode != null
      ? 'PdfException: $message (Status: $statusCode)'
      : 'PdfException: $message';
}