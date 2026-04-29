import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ratnakokshi_application/models/diksharthi_model.dart';
import 'package:ratnakokshi_application/saff_Screen/add_diksharthi_form.dart';
import 'package:ratnakokshi_application/services/diksharthi_service.dart';
import 'package:ratnakokshi_application/services/pdf_service.dart';

// PDF packages
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _DiksharthiScreenState();
}

class _DiksharthiScreenState extends State<StaffScreen> {
  List<Diksharthi> diksharthiList = [];
  late final Map<String, Map<String, dynamic>> _diksharthiDetails;
  List<Diksharthi> _filteredList = [];
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchDiksharthiData();
    _searchController.addListener(_filterSearch);
  }

  Future<void> _fetchDiksharthiData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      print('🔍 Starting API fetch...');
      final apiData = await DiksharthiService.fetchDiksharthi();
      print('📊 API Response: ${apiData.length} items received');
      print('📋 API Data: $apiData');

      // Parse API response to Diksharthi objects
      List<Diksharthi> fetchedDiksharthi = [];
      for (var item in apiData) {
        print('📄 Processing item: $item');
        // Handle different possible API response structures
        String id = item['id']?.toString() ?? '';
        String name = item['sadhu_sadhvi_name']?.toString() ?? '';
        String sect = item['samudaay']?.toString() ?? '';
        String pad = item['pad']?.toString() ?? '';
        String status = item['is_alive']?.toString() ?? 'No';

        print('🆔 ID: $id, 📝 Name: $name');

        // Skip items with empty required fields
        if (id.isNotEmpty && name.isNotEmpty) {
          fetchedDiksharthi.add(
            Diksharthi(
              id: id,
              name: name,
              sect: sect,
              pad: pad,
              status: status,
            ),
          );
        }
      }

      print(
        '✅ Successfully parsed ${fetchedDiksharthi.length} Diksharthi items',
      );
      if (fetchedDiksharthi.isNotEmpty) {
        print(
          '📋 First item: ${fetchedDiksharthi[0].name} (${fetchedDiksharthi[0].id})',
        );
      }

      setState(() {
        diksharthiList = fetchedDiksharthi;
        _diksharthiDetails = {
          for (final d in diksharthiList)
            d.id: {
              'id': d.id,
              'name': d.name,
              'samudaay': d.sect,
              'pad': d.pad,
              'isAlive': d.status,
            },
        };
        _filteredList = diksharthiList;
        _isLoading = false;
      });
    } catch (e) {
      print('❌ Error fetching data: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load data: ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterSearch() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredList = diksharthiList.where((d) {
        return d.name.toLowerCase().contains(query) ||
            d.id.toLowerCase().contains(query) ||
            d.sect.toLowerCase().contains(query);
      }).toList();
    });
  }

  String _generateNextId() {
    final nextNumber =
        diksharthiList
            .map(
              (d) => int.tryParse(d.id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
            )
            .fold<int>(0, (max, value) => value > max ? value : max) +
        1;
    return 'DKS${nextNumber.toString().padLeft(4, '0')}';
  }

  Future<void> _navigateToAddForm() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddDiksharthiForm()),
    );
    if (result != null && result is Map<String, dynamic>) {
      final id = _generateNextId();
      final diksharthi = Diksharthi(
        id: id,
        name: (result['name'] ?? '').toString(),
        sect: (result['samudaay'] ?? '').toString(),
        pad: (result['pad'] ?? '').toString(),
        status: (result['isAlive'] ?? 'No').toString(),
      );

      setState(() {
        diksharthiList.insert(0, diksharthi);
        _diksharthiDetails[id] = {...result, 'id': id};
        _filteredList = diksharthiList;
        _searchController.clear();
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Diksharthi added successfully!"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // Generate PDF for ALL filtered records
  Future<Uint8List> _generateAllPDFBytes() async {
    final pdf = pw.Document();
    final headers = ['ID', 'Name', 'Sect', 'Pad', 'Status'];
    final rows = _filteredList.map((item) {
      return [item.id, item.name, item.sect, item.pad, item.status];
    }).toList();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Center(
            child: pw.Column(
              children: [
                pw.Text(
                  'Ratnakukshi Family',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  'Diksharthi Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: rows,
            border: pw.TableBorder.all(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
            headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
          ),
          pw.SizedBox(height: 20),
          pw.Text(
            'Generated on: ${DateTime.now().toLocal()}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.Text(
            'Total records: ${_filteredList.length}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );
    return await pdf.save();
  }

  // Generate PDF for a SINGLE Diksharthi
  Future<Uint8List> _generateSinglePDFBytes(Diksharthi d) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                'Ratnakukshi Family',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                'Diksharthi Details',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'ID: ${d.id}',
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Name: ${d.name}',
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Sect: ${d.sect}',
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Pad: ${d.pad}',
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      'Status: ${d.status}',
                      style: const pw.TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 30),
              pw.Text(
                'Generated on: ${DateTime.now().toLocal()}',
                style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          ),
        ),
      ),
    );
    return await pdf.save();
  }

  // Export ALL records
  Future<void> _exportAllToPDF() async {
    if (_filteredList.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No data to export")));
      return;
    }
    final pdfBytes = await _generateAllPDFBytes();
    final output = await getTemporaryDirectory();
    final file = File(
      "${output.path}/all_diksharthis_${DateTime.now().millisecondsSinceEpoch}.pdf",
    );
    await file.writeAsBytes(pdfBytes);
    _showPDFSuccessDialog(file);
  }

  // Export SINGLE record - Using API endpoint with fallback
  Future<void> _exportSingleToPDF(Diksharthi d) async {
    try {
      final pdfResult = await PdfService.downloadPdf(
        context: context,
        id: d.id,
        name: d.name,
      );
      _showPdfResultDialog(pdfResult);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showPdfResultDialog(PdfResult pdfResult) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          pdfResult.source == PdfSource.api
              ? "PDF Downloaded"
              : "PDF Generated",
        ),
        content: Text(
          pdfResult.source == PdfSource.api
              ? "PDF downloaded from server successfully."
              : "PDF generated locally (server unavailable).",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              PdfService.openPdf(pdfResult);
            },
            child: const Text("Open"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              PdfService.sharePdf(pdfResult);
            },
            child: const Text("Share"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  Future<void> _sendSingleToOperationManager(Diksharthi d) async {
    final pdfBytes = await _generateSinglePDFBytes(d);
    final output = await getTemporaryDirectory();
    final file = File(
      "${output.path}/${d.id}_${d.name.replaceAll(' ', '_')}_manager.pdf",
    );
    await file.writeAsBytes(pdfBytes);
    await Printing.sharePdf(
      bytes: await file.readAsBytes(),
      filename: file.path.split('/').last,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${d.name} ready to send to Operation Manager"),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Send all records to Operation Manager
  Future<void> _sendToOperationManager() async {
    if (_filteredList.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No data to send")));
      return;
    }
    final pdfBytes = await _generateAllPDFBytes();
    final output = await getTemporaryDirectory();
    final file = File(
      "${output.path}/report_for_manager_${DateTime.now().millisecondsSinceEpoch}.pdf",
    );
    await file.writeAsBytes(pdfBytes);
    await Printing.sharePdf(
      bytes: await file.readAsBytes(),
      filename: file.path.split('/').last,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ready to send to Operation Manager"),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showPDFSuccessDialog(File pdfFile) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("PDF Exported"),
        content: const Text(
          "PDF generated successfully. What would you like to do?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Printing.sharePdf(
                bytes: await pdfFile.readAsBytes(),
                filename: pdfFile.path.split('/').last,
              );
            },
            child: const Text("Share"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Printing.layoutPdf(
                onLayout: (PdfPageFormat format) async => pdfFile.readAsBytes(),
              );
            },
            child: const Text("Open"),
          ),
        ],
      ),
    );
  }

  void _viewDetails(Diksharthi d) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(d.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${d.id}"),
            Text("Sect: ${d.sect}"),
            Text("Pad: ${d.pad}"),
            Text("Status: ${d.status}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _editDiksharthi(Diksharthi d) async {
    final initialData = Map<String, dynamic>.from(
      _diksharthiDetails[d.id] ??
          {
            'id': d.id,
            'name': d.name,
            'samudaay': d.sect,
            'pad': d.pad,
            'isAlive': d.status,
          },
    );

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddDiksharthiForm(initialData: initialData),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        d.name = (result['name'] ?? d.name).toString();
        d.sect = (result['samudaay'] ?? d.sect).toString();
        d.pad = (result['pad'] ?? d.pad).toString();
        d.status = (result['isAlive'] ?? d.status).toString();
        _diksharthiDetails[d.id] = {...result, 'id': d.id};
        final query = _searchController.text.toLowerCase();
        _filteredList = diksharthiList.where((item) {
          return item.name.toLowerCase().contains(query) ||
              item.id.toLowerCase().contains(query) ||
              item.sect.toLowerCase().contains(query);
        }).toList();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Diksharthi updated successfully"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // 🔥 CARD WITH THREE SMALL BUTTONS
  Widget buildProfessionalCard(Diksharthi d) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _viewDetails(d),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with ID and status badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'M.S.ID: ${d.id}',
                        style: TextStyle(
                          color: Colors.indigo.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // _buildStatusBadge(d.status),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  d.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildDetailChip(Icons.group, d.sect),
                    const SizedBox(width: 12),
                    _buildDetailChip(Icons.verified_user, d.pad),
                  ],
                ),
                const SizedBox(height: 16),
                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: _buildSmallButton(
                        icon: Icons.visibility,
                        label: "View",
                        color: Colors.blue,
                        onPressed: () => _viewDetails(d),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSmallButton(
                        icon: Icons.edit,
                        label: "Edit",
                        color: Colors.green,
                        onPressed: () => _editDiksharthi(d),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildSmallButton(
                        icon: Icons.send,
                        label: "Operation Manager",
                        color: Colors.deepPurple,
                        onPressed: () => _sendSingleToOperationManager(d),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildSmallButton(
                        icon: Icons.picture_as_pdf,
                        label: "PDF",
                        color: Colors.red,
                        onPressed: () => _exportSingleToPDF(d),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper for small buttons (used in card)
  Widget _buildSmallButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      height: 36,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  // Widget _buildStatusBadge(String status) {
  //   bool isActive = status.toLowerCase() == 'yes';
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
  //     decoration: BoxDecoration(
  //       color: isActive ? Colors.green.shade50 : Colors.red.shade50,
  //       borderRadius: BorderRadius.circular(20),
  //       border: Border.all(
  //         color: isActive ? Colors.green.shade200 : Colors.red.shade200,
  //       ),
  //     ),
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Icon(
  //           isActive ? Icons.check_circle : Icons.cancel,
  //           size: 14,
  //           color: isActive ? Colors.green.shade700 : Colors.red.shade700,
  //         ),
  //         const SizedBox(width: 4),
  //         Text(
  //           isActive ? "Active" : "Inactive",
  //           style: TextStyle(
  //             fontSize: 12,
  //             fontWeight: FontWeight.w500,
  //             color: isActive ? Colors.green.shade700 : Colors.red.shade700,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildDetailChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade600),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }

  // Widget _buildActionButton({
  //   required IconData icon,
  //   required String label,
  //   required Color color,
  //   required VoidCallback onTap,
  // }) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 4),
  //     child: Material(
  //       color: Colors.transparent,
  //       child: InkWell(
  //         onTap: onTap,
  //         borderRadius: BorderRadius.circular(30),
  //         child: Container(
  //           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  //           decoration: BoxDecoration(
  //             color: color.withValues(alpha: 0.1),
  //             borderRadius: BorderRadius.circular(30),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Dashboard",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        centerTitle: false,
        actions: [
          // Send to Operation Manager (adjusted style)
          // _buildActionButton(
          //   icon: Icons.send,
          //   label: "Send to Manager",
          //   color: Colors.deepPurple,
          //   onTap: _sendToOperationManager,
          // ),
          // const SizedBox(width: 8),
          // // Export All button (renamed from "Export")
          // _buildActionButton(
          //   icon: Icons.download,
          //   label: "Export All",
          //   color: Colors.indigo,
          //   onTap: _exportAllToPDF,
          // ),
          // const SizedBox(width: 16),
          // Add button
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FloatingActionButton.small(
              onPressed: _navigateToAddForm,
              backgroundColor: Colors.orange,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade100,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by ID, name, or sect...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterSearch();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          // Result count
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          //   child: Row(
          //     children: [
          //       const Icon(Icons.list_alt, size: 18, color: Colors.grey),
          //       const SizedBox(width: 6),
          //       Text(
          //         "Showing ${_filteredList.length} result(s)",
          //         style: const TextStyle(fontSize: 13, color: Colors.grey),
          //       ),
          //       const Spacer(),
          //       if (_filteredList.isNotEmpty)
          //         Text(
          //           "Last updated: ${DateTime.now().toLocal().toString().substring(0, 16)}",
          //           style: const TextStyle(fontSize: 11, color: Colors.grey),
          //         ),
          //     ],
          //   ),
          // ),
          // List with pull-to-refresh
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchDiksharthiData,
              child: _isLoading
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text("Loading data..."),
                        ],
                      ),
                    )
                  : _errorMessage.isNotEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error,
                            size: 64,
                            color: Colors.red.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _errorMessage,
                            style: TextStyle(color: Colors.red.shade600),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _fetchDiksharthiData,
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    )
                  : _filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_off,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No Diksharthi records found.",
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _fetchDiksharthiData,
                            child: const Text("Refresh"),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: _filteredList.length,
                      itemBuilder: (context, index) =>
                          buildProfessionalCard(_filteredList[index]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
