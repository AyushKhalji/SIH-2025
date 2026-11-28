import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeline_tile/timeline_tile.dart';

class ApplicationTrackingScreen extends StatefulWidget {
  const ApplicationTrackingScreen({super.key});

  @override
  State<ApplicationTrackingScreen> createState() => _ApplicationTrackingScreenState();
}

class _ApplicationTrackingScreenState extends State<ApplicationTrackingScreen> {
  final _supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();
  
  bool _isLoading = false;
  Map<String, dynamic>? _applicationData;
  String? _errorMessage;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _trackApplication() async {
    final query = _searchController.text.trim();
    
    if (query.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter Application ID or Phone Number';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _applicationData = null;
    });

    try {
      // Try to find by application ID or phone
      final response = await _supabase
          .from('beneficiaries')
          .select()
          .or('application_id.eq.$query,phone.eq.$query')
          .maybeSingle();

      if (response == null) {
        setState(() {
          _errorMessage = 'No application found with this ID or Phone Number';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _applicationData = response;
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _errorMessage = 'Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Application'),
        backgroundColor: Colors.indigo[700],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search Section
            _buildSearchSection(),
            
            const SizedBox(height: 24),
            
            // Loading
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              ),
            
            // Error Message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[300]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red[900]),
                      ),
                    ),
                  ],
                ),
              ),
            
            // Application Details
            if (_applicationData != null) ...[
              _buildApplicationCard(),
              const SizedBox(height: 24),
              _buildTimelineTracking(),
              const SizedBox(height: 24),
              _buildDocumentsSection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo[700]!, Colors.indigo[500]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🔍 Track Your Application',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Enter your Application ID or Phone Number',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'APP123456789 or 9876543210',
              hintStyle: const TextStyle(color: Colors.white54),
              prefixIcon: const Icon(Icons.search, color: Colors.white),
              filled: true,
              fillColor: Colors.white.withOpacity(0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white, width: 2),
              ),
            ),
            onSubmitted: (_) => _trackApplication(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _trackApplication,
              icon: const Icon(Icons.track_changes),
              label: const Text('Track Application'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.indigo[700],
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationCard() {
    final status = _applicationData!['status'] ?? 'Pending';
    final statusColor = _getStatusColor(status);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Application Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(_getStatusIcon(status), 
                         color: statusColor, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildDetailRow('Application ID', _applicationData!['application_id']),
          _buildDetailRow('Full Name', _applicationData!['full_name']),
          _buildDetailRow('Phone', _applicationData!['phone']),
          _buildDetailRow('Email', _applicationData!['email'] ?? 'N/A'),
          _buildDetailRow('Scheme', _applicationData!['scheme']),
          _buildDetailRow('Gender', _applicationData!['gender']),
          _buildDetailRow('City', _applicationData!['city']),
          _buildDetailRow('State', _applicationData!['state']),
          _buildDetailRow('Applied On', _formatDate(_applicationData!['created_at'])),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'N/A',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineTracking() {
    final status = _applicationData!['status'] ?? 'Pending';
    final createdAt = _applicationData!['created_at'];
    final updatedAt = _applicationData!['updated_at'];
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Application Timeline',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Submitted
          _buildTimelineTile(
            isFirst: true,
            isLast: false,
            isPast: true,
            title: 'Application Submitted',
            subtitle: _formatDate(createdAt),
            icon: Icons.description,
            iconColor: Colors.blue,
          ),
          
          // Under Review
          _buildTimelineTile(
            isFirst: false,
            isLast: false,
            isPast: status != 'Pending',
            title: 'Under Review',
            subtitle: status == 'Under Review' 
                ? 'Currently reviewing your application' 
                : status != 'Pending'
                    ? 'Reviewed'
                    : 'Waiting for review',
            icon: Icons.rate_review,
            iconColor: Colors.orange,
          ),
          
          // Document Verification
          _buildTimelineTile(
            isFirst: false,
            isLast: false,
            isPast: status == 'Approved' || status == 'Rejected',
            title: 'Document Verification',
            subtitle: status == 'Approved' || status == 'Rejected'
                ? 'Verification completed'
                : 'Pending verification',
            icon: Icons.verified_user,
            iconColor: Colors.purple,
          ),
          
          // Final Status
          _buildTimelineTile(
            isFirst: false,
            isLast: true,
            isPast: status == 'Approved' || status == 'Rejected',
            title: status == 'Approved' 
                ? 'Application Approved ✓' 
                : status == 'Rejected'
                    ? 'Application Rejected ✗'
                    : 'Final Decision',
            subtitle: status == 'Approved' || status == 'Rejected'
                ? _formatDate(updatedAt)
                : 'Decision pending',
            icon: status == 'Approved' 
                ? Icons.check_circle 
                : status == 'Rejected'
                    ? Icons.cancel
                    : Icons.hourglass_empty,
            iconColor: status == 'Approved' 
                ? Colors.green 
                : status == 'Rejected'
                    ? Colors.red
                    : Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineTile({
    required bool isFirst,
    required bool isLast,
    required bool isPast,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return TimelineTile(
      isFirst: isFirst,
      isLast: isLast,
      beforeLineStyle: LineStyle(
        color: isPast ? iconColor : Colors.grey[300]!,
        thickness: 3,
      ),
      indicatorStyle: IndicatorStyle(
        width: 50,
        height: 50,
        indicator: Container(
          decoration: BoxDecoration(
            color: isPast ? iconColor : Colors.grey[300],
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: isPast ? iconColor.withOpacity(0.3) : Colors.grey.withOpacity(0.1),
                spreadRadius: 2,
                blurRadius: 8,
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
      endChild: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isPast ? Colors.black87 : Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: isPast ? Colors.grey[700] : Colors.grey[400],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Uploaded Documents',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildDocumentItem('Photo', _applicationData!['photo_url']),
          _buildDocumentItem('Aadhaar Card', _applicationData!['aadhaar_url']),
          _buildDocumentItem('PAN Card', _applicationData!['pan_url']),
          _buildDocumentItem('Voter ID', _applicationData!['voter_id_url']),
          _buildDocumentItem('Ration Card', _applicationData!['ration_card_url']),
        ],
      ),
    );
  }

  Widget _buildDocumentItem(String name, String? url) {
    final bool hasDocument = url != null && url.isNotEmpty;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasDocument ? Colors.green[50] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasDocument ? Colors.green[200]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasDocument ? Icons.check_circle : Icons.remove_circle_outline,
            color: hasDocument ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: hasDocument ? Colors.black87 : Colors.grey[600],
              ),
            ),
          ),
          Text(
            hasDocument ? 'Uploaded' : 'Not Uploaded',
            style: TextStyle(
              fontSize: 12,
              color: hasDocument ? Colors.green[700] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Under Review':
        return Colors.blue;
      case 'Pending':
      default:
        return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_circle;
      case 'Rejected':
        return Icons.cancel;
      case 'Under Review':
        return Icons.rate_review;
      case 'Pending':
      default:
        return Icons.pending;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }
}

/*
DEPENDENCIES:
-------------
Add to pubspec.yaml:

dependencies:
  timeline_tile: ^2.0.0
  supabase_flutter: ^2.5.0

Then run:
  flutter pub get

DATABASE SETUP:
--------------
Add these columns to 'beneficiaries' table:

ALTER TABLE beneficiaries ADD COLUMN status TEXT DEFAULT 'Pending';
ALTER TABLE beneficiaries ADD COLUMN updated_at TIMESTAMP DEFAULT NOW();

Create a trigger to auto-update 'updated_at':

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$ language 'plpgsql';

CREATE TRIGGER update_beneficiaries_updated_at 
    BEFORE UPDATE ON beneficiaries 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

USAGE:
------
// Navigate to tracking screen
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const ApplicationTrackingScreen(),
  ),
);

// Or add to your home screen as a button
ElevatedButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ApplicationTrackingScreen(),
      ),
    );
  },
  icon: const Icon(Icons.track_changes),
  label: const Text('Track Application'),
);
*/