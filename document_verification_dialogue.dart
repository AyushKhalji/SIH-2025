import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DocumentVerificationDialog extends StatelessWidget {
  final String documentType;
  final Map<String, dynamic> verificationResult;

  const DocumentVerificationDialog({
    Key? key,
    required this.documentType,
    required this.verificationResult,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isVerified = verificationResult['verified'] ?? false;
    final bool existsInDB = verificationResult['exists_in_db'] ?? false;
    final String confidence = verificationResult['confidence'] ?? 'unknown';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isVerified ? Colors.green[700] : Colors.orange[700],
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isVerified ? Icons.verified : Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$documentType Verification',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          isVerified
                              ? 'Document verified successfully'
                              : 'Verification incomplete',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Verification Status Card
                    _buildStatusCard(isVerified, existsInDB, confidence),
                    
                    SizedBox(height: 20),

                    // Document Number Section
                    _buildDocumentNumberSection(),

                    SizedBox(height: 20),

                    // Database Details Section
                    if (existsInDB && isVerified) ...[
                      _buildDatabaseDetailsSection(),
                      SizedBox(height: 20),
                    ],

                    // Name Matching Section
                    if (verificationResult['name_match_score'] != null) ...[
                      _buildNameMatchingSection(),
                      SizedBox(height: 20),
                    ],

                    // DOB Matching Section
                    if (verificationResult['dob_matched'] != null) ...[
                      _buildDOBMatchingSection(),
                      SizedBox(height: 20),
                    ],

                    // Raw OCR Text
                    _buildRawTextSection(),
                  ],
                ),
              ),
            ),

            // Footer Actions
            Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Close'),
                  ),
                  SizedBox(width: 10),
                  if (isVerified)
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.check_circle),
                      label: Text('Accept'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(bool isVerified, bool existsInDB, String confidence) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isVerified ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isVerified ? Colors.green[300]! : Colors.orange[300]!,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isVerified ? Icons.check_circle : Icons.info,
                color: isVerified ? Colors.green[700] : Colors.orange[700],
              ),
              SizedBox(width: 10),
              Text(
                'Verification Status',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isVerified ? Colors.green[900] : Colors.orange[900],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _buildStatusRow('Document Type', documentType),
          _buildStatusRow('Database Status', 
              existsInDB ? 'Found in Database' : 'Not Found in Database'),
          _buildStatusRow('Verification', 
              isVerified ? 'Verified ✓' : 'Not Verified'),
          _buildStatusRow('Confidence Level', confidence.toUpperCase()),
          if (verificationResult['db_message'] != null)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                verificationResult['db_message'],
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[700],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentNumberSection() {
    String? docNumber;
    String numberLabel = 'Document Number';

    if (verificationResult['aadhaar_number'] != null) {
      docNumber = verificationResult['aadhaar_number'];
      numberLabel = 'Aadhaar Number';
    } else if (verificationResult['pan_number'] != null) {
      docNumber = verificationResult['pan_number'];
      numberLabel = 'PAN Number';
    } else if (verificationResult['voter_id'] != null) {
      docNumber = verificationResult['voter_id'];
      numberLabel = 'Voter ID Number';
    } else if (verificationResult['ration_card'] != null) {
      docNumber = verificationResult['ration_card'];
      numberLabel = 'Ration Card Number';
    }

    if (docNumber == null) {
      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red[300]!),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[700]),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Could not extract document number from image',
                style: TextStyle(color: Colors.red[900]),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.credit_card, color: Colors.blue[700]),
              SizedBox(width: 10),
              Text(
                numberLabel,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.blue[900],
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Text(
                    docNumber,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10),
              IconButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: docNumber!));
                },
                icon: Icon(Icons.copy, color: Colors.blue[700]),
                tooltip: 'Copy',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatabaseDetailsSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.storage, color: Colors.green[700]),
              SizedBox(width: 10),
              Text(
                'Database Records',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.green[900],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          if (verificationResult['db_name'] != null)
            _buildDetailRow('Name', verificationResult['db_name']),
          if (verificationResult['db_dob'] != null)
            _buildDetailRow('Date of Birth', verificationResult['db_dob']),
          if (verificationResult['db_gender'] != null)
            _buildDetailRow('Gender', verificationResult['db_gender']),
          if (verificationResult['db_address'] != null)
            _buildDetailRow('Address', verificationResult['db_address']),
          if (verificationResult['db_state'] != null)
            _buildDetailRow('State', verificationResult['db_state']),
          if (verificationResult['db_pincode'] != null)
            _buildDetailRow('PIN Code', verificationResult['db_pincode']),
          if (verificationResult['db_father_name'] != null)
            _buildDetailRow('Father\'s Name', verificationResult['db_father_name']),
          if (verificationResult['db_card_type'] != null)
            _buildDetailRow('Card Type', verificationResult['db_card_type']),
          if (verificationResult['db_constituency'] != null)
            _buildDetailRow('Constituency', verificationResult['db_constituency']),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value?.toString() ?? 'N/A',
              style: TextStyle(
                color: Colors.black87,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameMatchingSection() {
    final int matchScore = verificationResult['name_match_score'] ?? 0;
    final bool nameMatched = verificationResult['name_matched'] ?? false;
    final String ocrName = verificationResult['ocr_name'] ?? '';
    final String dbName = verificationResult['db_name'] ?? '';

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: nameMatched ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: nameMatched ? Colors.green[300]! : Colors.orange[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                nameMatched ? Icons.check_circle : Icons.warning_amber,
                color: nameMatched ? Colors.green[700] : Colors.orange[700],
              ),
              SizedBox(width: 10),
              Text(
                'Name Verification',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: nameMatched ? Colors.green[900] : Colors.orange[900],
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: nameMatched ? Colors.green[700] : Colors.orange[700],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$matchScore% Match',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _buildDetailRow('OCR Extracted', ocrName),
          _buildDetailRow('Database Record', dbName),
          SizedBox(height: 8),
          LinearProgressIndicator(
            value: matchScore / 100,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              matchScore >= 80
                  ? Colors.green
                  : matchScore >= 60
                      ? Colors.orange
                      : Colors.red,
            ),
            minHeight: 8,
          ),
          SizedBox(height: 8),
          Text(
            nameMatched
                ? '✓ Names match sufficiently'
                : '⚠ Names do not match closely',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: nameMatched ? Colors.green[800] : Colors.orange[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDOBMatchingSection() {
    final bool dobMatched = verificationResult['dob_matched'] ?? false;
    final String ocrDob = verificationResult['ocr_dob'] ?? '';
    final String dbDob = verificationResult['db_dob'] ?? '';

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dobMatched ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: dobMatched ? Colors.green[300]! : Colors.orange[300]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                dobMatched ? Icons.check_circle : Icons.warning_amber,
                color: dobMatched ? Colors.green[700] : Colors.orange[700],
              ),
              SizedBox(width: 10),
              Text(
                'Date of Birth Verification',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: dobMatched ? Colors.green[900] : Colors.orange[900],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _buildDetailRow('OCR Extracted', ocrDob),
          _buildDetailRow('Database Record', dbDob),
          SizedBox(height: 8),
          Text(
            dobMatched ? '✓ Date of Birth matches' : '⚠ Date of Birth mismatch',
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: dobMatched ? Colors.green[800] : Colors.orange[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRawTextSection() {
    final String rawText = verificationResult['raw_text'] ?? 'No text extracted';

    return ExpansionTile(
      title: Row(
        children: [
          Icon(Icons.text_snippet, size: 18),
          SizedBox(width: 10),
          Text(
            'Raw OCR Text',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12),
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: SelectableText(
            rawText,
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'monospace',
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}