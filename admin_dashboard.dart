import 'package:flutter/material.dart';
import 'supabase_service.dart';
import 'package:excel/excel.dart' as excel_lib;
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'dart:html' as html;

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final SupabaseService _supabaseService = SupabaseService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Map<String, dynamic>> _allBeneficiaries = [];
  List<Map<String, dynamic>> _filteredBeneficiaries = [];
  bool _isLoading = true;
  String _selectedStatus = 'All';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadBeneficiaries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBeneficiaries() async {
    setState(() => _isLoading = true);
    try {
      final data = await _supabaseService.getAllBeneficiaries();
      setState(() {
        _allBeneficiaries = data;
        _isLoading = false;
        _applyAllFilters();
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  void _applyAllFilters() {
    List<Map<String, dynamic>> tempFilteredList = _allBeneficiaries;

    final String searchQuery = _searchController.text.toLowerCase();
    if (searchQuery.isNotEmpty) {
      tempFilteredList = tempFilteredList.where((beneficiary) {
        final appId = beneficiary['application_id']?.toString().toLowerCase() ?? '';
        final name = beneficiary['full_name']?.toString().toLowerCase() ?? '';
        final phone = beneficiary['phone']?.toString().toLowerCase() ?? '';
        return appId.contains(searchQuery) ||
               name.contains(searchQuery) ||
               phone.contains(searchQuery);
      }).toList();
    }

    if (_selectedStatus != 'All') {
      tempFilteredList = tempFilteredList.where((beneficiary) {
        return beneficiary['status']?.toString().toLowerCase() == _selectedStatus.toLowerCase();
      }).toList();
    }

    if (_startDate != null && _endDate != null) {
      tempFilteredList = tempFilteredList.where((beneficiary) {
        if (beneficiary['created_at'] == null) return false;
        try {
          DateTime createdDate = DateTime.parse(beneficiary['created_at']);
          DateTime start = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
          DateTime end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
          return createdDate.isAfter(start.subtract(const Duration(seconds: 1))) && createdDate.isBefore(end);
        } catch (e) {
          return false;
        }
      }).toList();
    }

    setState(() {
      _filteredBeneficiaries = tempFilteredList;
    });
  }

  void _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _applyAllFilters();
    }
  }

  void _clearDateFilter() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
    _applyAllFilters();
  }

  // FIXED #4: Exports the FILTERED list, not the entire database.
  Future<void> _exportToExcel() async {
    try {
      if (_filteredBeneficiaries.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No data to export.'), backgroundColor: Colors.orange,),
        );
        return;
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Generating Excel file...')),
      );

      var excelFile = excel_lib.Excel.createExcel();
      excel_lib.Sheet sheetObject = excelFile['Beneficiaries'];

      sheetObject.appendRow([
        'Application ID', 'Full Name', 'Date of Birth', 'Gender', 'Phone', 'Email',
        'Address', 'City', 'State', 'PIN Code', 'Scheme', 'Status', 'Created At'
      ]);

      // Using the correct list: _filteredBeneficiaries
      for (var beneficiary in _filteredBeneficiaries) {
        sheetObject.appendRow([
          beneficiary['application_id'], beneficiary['full_name'], beneficiary['date_of_birth'],
          beneficiary['gender'], beneficiary['phone'], beneficiary['email'], beneficiary['address'],
          beneficiary['city'], beneficiary['state'], beneficiary['pincode'], beneficiary['scheme'],
          beneficiary['status'], beneficiary['created_at']
        ]);
      }

      var fileBytes = excelFile.encode();
      if (fileBytes == null) return;
      
      final fileName = 'beneficiaries_${DateTime.now().toIso8601String()}.xlsx';

      if (kIsWeb) {
        final blob = html.Blob([fileBytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
        final url = html.Url.createObjectUrlFromBlob(blob);
        final anchor = html.AnchorElement(href: url)
          ..target = 'blank'
          ..download = fileName
          ..click();
        html.Url.revokeObjectUrl(url);
      } else {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/$fileName';
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);
        await OpenFilex.open(filePath);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Excel file generated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'pending':
      default:
        return Icons.pending;
    }
  }

  // FIXED #1: Properly formatted beneficiary details dialog.
  void _showBeneficiaryDetails(Map<String, dynamic> beneficiary) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.person, color: Colors.indigo.shade700),
            const SizedBox(width: 10),
            const Text('Beneficiary Details'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Application ID', beneficiary['application_id']),
              const Divider(),
              _buildDetailRow('Full Name', beneficiary['full_name']),
              _buildDetailRow('Date of Birth', beneficiary['date_of_birth']),
              _buildDetailRow('Gender', beneficiary['gender']),
              const Divider(),
              _buildDetailRow('Phone', beneficiary['phone']),
              _buildDetailRow('Email', beneficiary['email'] ?? 'N/A'),
              const Divider(),
              _buildDetailRow('Address', beneficiary['address']),
              _buildDetailRow('City', beneficiary['city']),
              _buildDetailRow('State', beneficiary['state']),
              _buildDetailRow('PIN Code', beneficiary['pincode']),
              const Divider(),
              _buildDetailRow('Scheme', beneficiary['scheme']),
              const Divider(),
              if (beneficiary['aadhaar_url'] != null || beneficiary['pan_url'] != null || beneficiary['voter_id_url'] != null || beneficiary['ration_card_url'] != null) ...[
                const Text('Uploaded Documents:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    if (beneficiary['aadhaar_url'] != null) _buildDocumentChip('Aadhaar', beneficiary['aadhaar_url']),
                    if (beneficiary['pan_url'] != null) _buildDocumentChip('PAN', beneficiary['pan_url']),
                    if (beneficiary['voter_id_url'] != null) _buildDocumentChip('Voter ID', beneficiary['voter_id_url']),
                    if (beneficiary['ration_card_url'] != null) _buildDocumentChip('Ration Card', beneficiary['ration_card_url']),
                  ],
                ),
                const Divider(),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(beneficiary['status']).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _getStatusColor(beneficiary['status'])),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_getStatusIcon(beneficiary['status']), size: 16, color: _getStatusColor(beneficiary['status'])),
                        const SizedBox(width: 5),
                        Text(
                          beneficiary['status']?.toString().toUpperCase() ?? 'PENDING',
                          style: TextStyle(color: _getStatusColor(beneficiary['status']), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton.icon(
            onPressed: () { Navigator.pop(context); _showEditDialog(beneficiary); },
            icon: const Icon(Icons.edit),
            label: const Text('Edit'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentChip(String label, String url) {
    return InkWell(
      onTap: () => html.window.open(url, '_blank'),
      child: Chip(
        avatar: Icon(Icons.file_present, size: 18, color: Colors.blue.shade700),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        backgroundColor: Colors.blue.shade50,
        deleteIcon: const Icon(Icons.open_in_new, size: 16),
        onDeleted: () => html.window.open(url, '_blank'),
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120, child: Text('$label:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700))),
          Expanded(child: Text(value?.toString() ?? 'N/A', style: const TextStyle(color: Colors.black87))),
        ],
      ),
    );
  }

  // FIXED #2: Uses StatefulBuilder to allow the dropdown to update visually.
  void _showEditDialog(Map<String, dynamic> beneficiary) {
    String selectedStatus = beneficiary['status'] ?? 'pending';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.edit, color: Colors.indigo.shade700),
              const SizedBox(width: 10),
              const Text('Update Status'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Application ID: ${beneficiary['application_id']}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text('Name: ${beneficiary['full_name']}'),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(labelText: 'Status', border: OutlineInputBorder(), prefixIcon: Icon(Icons.assignment)),
                items: ['pending', 'approved', 'rejected']
                    .map((status) => DropdownMenuItem(
                          value: status,
                          child: Row(
                            children: [
                              Icon(_getStatusIcon(status), color: _getStatusColor(status), size: 20),
                              const SizedBox(width: 10),
                              Text(status.toUpperCase()),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selectedStatus = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await _updateStatus(beneficiary['id'], selectedStatus);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(String id, String newStatus) async {
    try {
      await _supabaseService.updateBeneficiaryStatus(id, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status updated successfully!'), backgroundColor: Colors.green),
        );
      }
      _loadBeneficiaries();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating status: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.indigo.shade700,
        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: _exportToExcel, tooltip: 'Export to Excel'),
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadBeneficiaries, tooltip: 'Refresh'),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade100,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by Application ID, Name, or Phone...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () { _searchController.clear(); _applyAllFilters(); },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (query) => _applyAllFilters(),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const Text('Filter: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 10),
                      _buildFilterChip('All', Icons.list),
                      _buildFilterChip('Pending', Icons.pending),
                      _buildFilterChip('Approved', Icons.check_circle),
                      _buildFilterChip('Rejected', Icons.cancel),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showDateRangePicker,
                        icon: const Icon(Icons.date_range, size: 18),
                        label: Text(
                          _startDate != null && _endDate != null
                              ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year} - ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                              : 'Filter by Date Range',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    if (_startDate != null && _endDate != null) ...[
                      const SizedBox(width: 8),
                      IconButton(onPressed: _clearDateFilter, icon: const Icon(Icons.clear, color: Colors.red, size: 20), tooltip: 'Clear date filter'),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            color: Colors.indigo.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Total', _allBeneficiaries.length, Colors.blue),
                _buildStatCard('Pending', _allBeneficiaries.where((b) => b['status'] == 'pending').length, Colors.orange),
                _buildStatCard('Approved', _allBeneficiaries.where((b) => b['status'] == 'approved').length, Colors.green),
                _buildStatCard('Rejected', _allBeneficiaries.where((b) => b['status'] == 'rejected').length, Colors.red),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredBeneficiaries.isEmpty
                    ? const Center(child: Text('No beneficiaries found with current filters.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredBeneficiaries.length,
                        itemBuilder: (context, index) {
                          final beneficiary = _filteredBeneficiaries[index];
                          // FIXED #3: Using the improved beneficiary card.
                          return _buildBeneficiaryCard(beneficiary);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    final isSelected = _selectedStatus == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Row(
          children: [
            Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.grey.shade700),
            const SizedBox(width: 5),
            Text(label),
          ],
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() { _selectedStatus = label; });
          _applyAllFilters();
        },
        selectedColor: Colors.indigo.shade700,
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.grey.shade700),
      ),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
      ],
    );
  }

  // FIXED #3: A more detailed and professional card for each beneficiary.
  Widget _buildBeneficiaryCard(Map<String, dynamic> beneficiary) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showBeneficiaryDetails(beneficiary),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(beneficiary['full_name'] ?? 'N/A', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('ID: ${beneficiary['application_id']}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(beneficiary['status']).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _getStatusColor(beneficiary['status'])),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_getStatusIcon(beneficiary['status']), size: 14, color: _getStatusColor(beneficiary['status'])),
                        const SizedBox(width: 5),
                        Text(
                          beneficiary['status']?.toString().toUpperCase() ?? 'PENDING',
                          style: TextStyle(fontSize: 11, color: _getStatusColor(beneficiary['status']), fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.phone, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Text(beneficiary['phone'] ?? 'N/A'),
                  const SizedBox(width: 20),
                  Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(child: Text('${beneficiary['city']}, ${beneficiary['state']}', overflow: TextOverflow.ellipsis)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.article, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      beneficiary['scheme'] ?? 'N/A',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}