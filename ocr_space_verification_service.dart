import 'dart:typed_data';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// OCR Space API Service - Works on Flutter Web!
/// Free API: 25,000 requests/month
class OCRSpaceVerificationService {
  final _supabase = Supabase.instance.client;
  
  // OCR Space API Key (Free tier)
  // Get your own key from: https://ocr.space/ocrapi
  static const String _apiKey = 'K87899142388957'; // Free API key
  static const String _apiUrl = 'https://api.ocr.space/parse/image';

  /// Extract text from image using OCR Space API
  Future<String> extractTextFromImage(Uint8List imageBytes) async {
    try {
      print('🔍 Starting OCR Space extraction...');
      
      // Convert image to base64
      String base64Image = base64Encode(imageBytes);
      
      // Prepare request
      var request = http.MultipartRequest('POST', Uri.parse(_apiUrl));
      
      // Add API key
      request.fields['apikey'] = _apiKey;
      
      // Add base64 image
      request.fields['base64Image'] = 'data:image/jpeg;base64,$base64Image';
      
      // OCR Engine (1 = default, 2 = better for handwriting)
      request.fields['OCREngine'] = '2';
      
      // Optimize for text extraction
      request.fields['isTable'] = 'false';
      request.fields['detectOrientation'] = 'true';
      request.fields['scale'] = 'true';
      
      print('📤 Sending request to OCR Space API...');
      
      // Send request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      
      print('📥 Response received');
      
      // Parse JSON response
      var jsonResponse = json.decode(responseData);
      
      if (jsonResponse['IsErroredOnProcessing'] == true) {
        print('❌ OCR Error: ${jsonResponse['ErrorMessage']}');
        return '';
      }
      
      // Extract parsed text
      String extractedText = '';
      if (jsonResponse['ParsedResults'] != null && 
          jsonResponse['ParsedResults'].length > 0) {
        extractedText = jsonResponse['ParsedResults'][0]['ParsedText'] ?? '';
      }
      
      print('✅ Text extracted: ${extractedText.length} characters');
      
      return extractedText.trim();
      
    } catch (e) {
      print('❌ OCR Space Error: $e');
      return '';
    }
  }

  /// Extract Aadhaar number (12 digits)
  String? extractAadhaarNumber(String text) {
    // Remove all whitespace and newlines
    String clean = text.replaceAll(RegExp(r'\s+'), '');
    
    // Pattern 1: 12 consecutive digits
    RegExp pattern1 = RegExp(r'\d{12}');
    var match = pattern1.firstMatch(clean);
    if (match != null) {
      print('📋 Found Aadhaar: ${match.group(0)}');
      return match.group(0);
    }
    
    // Pattern 2: With spaces (1234 5678 9012)
    RegExp pattern2 = RegExp(r'(\d{4})\s*(\d{4})\s*(\d{4})');
    var match2 = pattern2.firstMatch(text);
    if (match2 != null) {
      String number = '${match2.group(1)}${match2.group(2)}${match2.group(3)}';
      print('📋 Found Aadhaar: $number');
      return number;
    }
    
    // Find any 12-digit number
    List<String> numbers = clean.split(RegExp(r'\D+'));
    for (String num in numbers) {
      if (num.length == 12) {
        print('📋 Found Aadhaar: $num');
        return num;
      }
    }
    
    print('⚠️ Aadhaar number not found');
    return null;
  }

  /// Extract PAN number (ABCDE1234F)
  String? extractPANNumber(String text) {
    RegExp pattern = RegExp(r'[A-Z]{5}\d{4}[A-Z]', caseSensitive: false);
    var match = pattern.firstMatch(text.toUpperCase());
    if (match != null) {
      print('📋 Found PAN: ${match.group(0)}');
      return match.group(0)?.toUpperCase();
    }
    print('⚠️ PAN number not found');
    return null;
  }

  /// Extract Voter ID (ABC1234567)
  String? extractVoterIdNumber(String text) {
    RegExp pattern = RegExp(r'[A-Z]{3}\d{7}', caseSensitive: false);
    var match = pattern.firstMatch(text.toUpperCase());
    if (match != null) {
      print('📋 Found Voter ID: ${match.group(0)}');
      return match.group(0)?.toUpperCase();
    }
    print('⚠️ Voter ID not found');
    return null;
  }

  /// Extract Ration Card number
  String? extractRationCardNumber(String text) {
    // Pattern: RAT123456 or similar
    RegExp pattern1 = RegExp(r'[A-Z]{3}\d{6}', caseSensitive: false);
    var match1 = pattern1.firstMatch(text.toUpperCase());
    if (match1 != null) {
      print('📋 Found Ration Card: ${match1.group(0)}');
      return match1.group(0)?.toUpperCase();
    }
    
    // Pattern: OR12345678
    RegExp pattern2 = RegExp(r'[A-Z]{2}\d{8}', caseSensitive: false);
    var match2 = pattern2.firstMatch(text.toUpperCase());
    if (match2 != null) {
      print('📋 Found Ration Card: ${match2.group(0)}');
      return match2.group(0)?.toUpperCase();
    }
    
    print('⚠️ Ration Card number not found');
    return null;
  }

  /// Calculate name match percentage
  int calculateNameMatch(String name1, String name2) {
    final n1 = name1.toLowerCase().trim();
    final n2 = name2.toLowerCase().trim();

    if (n1 == n2) return 100;

    final words1 = n1.split(' ').where((w) => w.isNotEmpty).toSet();
    final words2 = n2.split(' ').where((w) => w.isNotEmpty).toSet();

    final intersection = words1.intersection(words2);
    final union = words1.union(words2);

    if (union.isEmpty) return 0;
    return (intersection.length / union.length * 100).round();
  }

  /// Extract name from document
  String? extractName(String text) {
    final lines = text.split('\n');
    final nameKeywords = ['name', 'Name', 'NAME'];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      for (var keyword in nameKeywords) {
        if (line.contains(keyword)) {
          // Name might be on next line
          if (i + 1 < lines.length) {
            final nextLine = lines[i + 1].trim();
            if (nextLine.isNotEmpty && nextLine.length > 3) {
              return nextLine;
            }
          }

          // Or after colon on same line
          if (line.contains(':')) {
            final parts = line.split(':');
            if (parts.length > 1) {
              final name = parts[1].trim();
              if (name.isNotEmpty && name.length > 3) {
                return name;
              }
            }
          }
        }
      }
    }
    return null;
  }

  /// Extract Date of Birth
  String? extractDateOfBirth(String text) {
    final patterns = [
      RegExp(r'\b\d{2}[/-]\d{2}[/-]\d{4}\b'),
      RegExp(r'\b\d{2}\.\d{2}\.\d{4}\b'),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        return match.group(0);
      }
    }
    return null;
  }

  /// Main verification function
  Future<Map<String, dynamic>> verifyDocumentWithSupabase(
    Uint8List imageBytes,
    String documentType,
  ) async {
    try {
      print('🔍 Starting verification for $documentType...');
      
      // Step 1: Extract text using OCR Space
      String extractedText = await extractTextFromImage(imageBytes);
      
      if (extractedText.isEmpty) {
        return {
          'verified': false,
          'exists': false,
          'confidence': 'low',
          'message': 'Could not extract text from image. Please upload a clearer image.',
          'raw_text': '',
          'document_number': null,
          'document_type': documentType,
        };
      }

      print('📄 Extracted text preview: ${extractedText.substring(0, extractedText.length > 100 ? 100 : extractedText.length)}...');

      // Step 2: Extract document number based on type
      String? documentNumber;
      String dbDocumentType;
      
      switch (documentType) {
        case 'Aadhaar Card':
          documentNumber = extractAadhaarNumber(extractedText);
          dbDocumentType = 'aadhaar';
          break;
        case 'PAN Card':
          documentNumber = extractPANNumber(extractedText);
          dbDocumentType = 'pan';
          break;
        case 'Voter ID':
          documentNumber = extractVoterIdNumber(extractedText);
          dbDocumentType = 'voter_id';
          break;
        case 'Ration Card':
          documentNumber = extractRationCardNumber(extractedText);
          dbDocumentType = 'ration_card';
          break;
        default:
          throw Exception('Unknown document type');
      }

      Map<String, dynamic> result = {
        'ocr_extracted': true,
        'raw_text': extractedText,
        'document_type': documentType,
      };

      // Add document number to result based on type
      switch (documentType) {
        case 'Aadhaar Card':
          result['aadhaar_number'] = documentNumber;
          break;
        case 'PAN Card':
          result['pan_number'] = documentNumber;
          break;
        case 'Voter ID':
          result['voter_id'] = documentNumber;
          break;
        case 'Ration Card':
          result['ration_card'] = documentNumber;
          break;
      }

      if (documentNumber == null) {
        result['verified'] = false;
        result['exists'] = false;
        result['confidence'] = 'low';
        result['message'] = 'Could not extract document number from image. Please ensure the document is clearly visible.';
        return result;
      }

      print('🔢 Extracted number: $documentNumber');

      // Step 3: Extract additional info
      final ocrName = extractName(extractedText);
      final ocrDob = extractDateOfBirth(extractedText);
      
      if (ocrName != null) result['ocr_name'] = ocrName;
      if (ocrDob != null) result['ocr_dob'] = ocrDob;

      // Step 4: Verify in Supabase database
      print('🗄️ Querying Supabase: verification_documents');
      print('   Document Type: $dbDocumentType');
      print('   Document Number: $documentNumber');

      final response = await _supabase
          .from('verification_documents')
          .select()
          .eq('document_type', dbDocumentType)
          .eq('document_number', documentNumber)
          .maybeSingle();

      if (response != null) {
        print('✅ Document verified in database!');
        
        result['verified'] = true;
        result['exists'] = true;
        result['exists_in_db'] = true;  // ✅ ADD THIS LINE 
        result['confidence'] = 'high';
        result['message'] = 'Document verified successfully from database';
        
        // Add database fields
        result['db_name'] = response['full_name'];
        result['db_dob'] = response['date_of_birth'];
        result['db_gender'] = response['gender'];
        result['db_address'] = response['address'];
        result['db_city'] = response['city'];
        result['db_state'] = response['state'];
        result['db_pincode'] = response['pincode'];
        result['db_father_name'] = response['father_name'];
        result['db_card_type'] = response['card_type'];
        result['db_constituency'] = response['constituency'];
        result['db_family_members'] = response['family_members'];
        result['status'] = response['status'];
        
        // Calculate name match if OCR extracted name
        if (ocrName != null) {
          final nameMatch = calculateNameMatch(ocrName, response['full_name']);
          result['name_match_score'] = nameMatch;
          result['name_matched'] = nameMatch >= 60;
          print('👤 Name match: $nameMatch%');
        }
        
        return result;
        
      } else {
        print('⚠️ Document not found in database');
        
        result['verified'] = false;
        result['exists'] = false;
        result['confidence'] = 'medium';
        result['message'] = 'Document number extracted successfully but not found in database. Please check the number: $documentNumber';
        
        return result;
      }

    } catch (e) {
      print('❌ Verification error: $e');
      return {
        'verified': false,
        'exists': false,
        'confidence': 'low',
        'message': 'Verification error: ${e.toString()}',
        'raw_text': '',
        'document_number': null,
        'document_type': documentType,
      };
    }
  }
}

/* ========================================
   SETUP INSTRUCTIONS
   ======================================== */

/*

1. Add to pubspec.yaml:
   dependencies:
     http: ^1.1.0
     supabase_flutter: (already added)

2. Run:
   flutter pub get

3. Replace import in registration_screen.dart:
   // OLD:
   import 'supabase_ocr_verification_service.dart';
   final GoogleMLKitOCRService _ocrService = GoogleMLKitOCRService();
   
   // NEW:
   import 'ocr_space_verification_service.dart';
   final OCRSpaceVerificationService _ocrService = OCRSpaceVerificationService();

4. FREE API KEY:
   - Using free tier: K87899142388957
   - 25,000 requests/month
   - Works on Flutter Web ✅
   
   Get your own key: https://ocr.space/ocrapi
   (No credit card required!)

5. WORKS ON:
   ✅ Flutter Web
   ✅ Android
   ✅ iOS
   ✅ Desktop

6. IMPORTANT:
   - Works perfectly with HTML-generated documents
   - Upload clear, high-resolution images
   - Document should be well-lit and properly aligned

*/