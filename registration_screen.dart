import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:async';
import 'supabase_service.dart';
import 'otp_service.dart';
import 'ocr_space_verification_service.dart';
import 'document_verification_dialogue.dart';

// Test data for quick form filling
class TestFormData {
  static final List<Map<String, dynamic>> testUsers = [
    {
      'full_name': 'Rajesh Kumar Singh',
      'phone': '9876543210',
      'email': 'rajesh.kumar@email.com',
      'date_of_birth': '15/05/1985',
      'gender': 'Male',
      'address': '123 MG Road',
      'city': 'Bhubaneswar',
      'state': 'Odisha',
      'pincode': '751001',
      'scheme': 'Pradhan Mantri Awas Yojana',
    },
    {
      'full_name': 'Priya Sharma',
      'phone': '8765432109',
      'email': 'priya.mohanty@email.com',
      'date_of_birth': '22/08/1995',
      'gender': 'Female',
      'address': '456 Park Street',
      'city': 'Cuttack',
      'state': 'Odisha',
      'pincode': '753001',
      'scheme': 'Biju Swasthya Kalyan Yojana',
    },
    {
      'full_name': 'Amit Patel',
      'phone': '7654321098',
      'email': 'subash.das@email.com',
      'date_of_birth': '10/12/1988',
      'gender': 'Male',
      'address': '789 Station Road',
      'city': 'Rourkela',
      'state': 'Odisha',
      'pincode': '769001',
      'scheme': 'PM Kisan Samman Nidhi',
    },
    {
      'full_name': 'Sunita Devi',
      'phone': '6543210987',
      'email': 'anita.patel@email.com',
      'date_of_birth': '03/03/1992',
      'gender': 'Female',
      'address': '321 Temple Street',
      'city': 'Puri',
      'state': 'Odisha',
      'pincode': '752001',
      'scheme': 'Ayushman Bharat',
    },
    {
      'full_name': 'Rahul Mishra',
      'phone': '5432109876',
      'email': 'ramesh.nayak@email.com',
      'date_of_birth': '18/07/1985',
      'gender': 'Male',
      'address': '654 Beach Road',
      'city': 'Berhampur',
      'state': 'Odisha',
      'pincode': '760001',
      'scheme': 'Pradhan Mantri Ujjwala Yojana (LPG)',
    },
  ];
}

class TestDataButton extends StatelessWidget {
  final Function(Map<String, dynamic>) onDataSelected;

  const TestDataButton({
    super.key,
    required this.onDataSelected,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.science),
      tooltip: 'Fill Test Data',
      onSelected: (index) {
        onDataSelected(TestFormData.testUsers[index]);
      },
      itemBuilder: (context) => [
        const PopupMenuItem<int>(
          enabled: false,
          child: Text(
            'Select Test User',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const PopupMenuDivider(),
        ...List.generate(
          TestFormData.testUsers.length,
          (index) => PopupMenuItem<int>(
            value: index,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TestFormData.testUsers[index]['full_name'],
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  TestFormData.testUsers[index]['phone'],
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;
  final SupabaseService _supabaseService = SupabaseService();
  final OTPService _otpService = OTPService();
  final OCRSpaceVerificationService _ocrService = OCRSpaceVerificationService();

  bool _isSubmitting = false;

  // Form Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  
  // OTP Controllers
  final TextEditingController _phoneOtpController = TextEditingController();
  final TextEditingController _emailOtpController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedGender;
  String? _selectedScheme;
  Uint8List? _webImage;

  // OCR verification results
  Map<String, dynamic>? _aadhaarOcrResult;
  Map<String, dynamic>? _panOcrResult;
  Map<String, dynamic>? _voterIdOcrResult;
  Map<String, dynamic>? _rationCardOcrResult;
  bool _isVerifyingDocument = false;
  
  // Document uploads
  Uint8List? _aadhaarDoc;
  Uint8List? _panDoc;
  Uint8List? _voterIdDoc;
  Uint8List? _rationCardDoc;

  // OTP verification status
  bool _phoneOtpSent = false;
  bool _emailOtpSent = false;
  bool _phoneVerified = false;
  bool _emailVerified = false;
  
  // Timer for resend OTP
  Timer? _phoneOtpTimer;
  Timer? _emailOtpTimer;
  int _phoneResendSeconds = 0;
  int _emailResendSeconds = 0;

  final ImagePicker _picker = ImagePicker();

  final List<String> _schemes = [
    'Pradhan Mantri Awas Yojana',
    'Ayushman Bharat',
    'PM Kisan Samman Nidhi',
    'Biju Swasthya Kalyan Yojana',
    'Pradhan Mantri Ujjwala Yojana (LPG)',
    'Sukanya Samriddhi Yojana (Girl Child)',
    'Atal Pension Yojana (Pension)',
    'PM Jan Dhan Yojana (Bank Account)',
    'Swachh Bharat Mission (Sanitation)',
    'Beti Bachao Beti Padhao (Girl Education)',
    'Other',
  ];

  @override
  void dispose() {
    _phoneOtpTimer?.cancel();
    _emailOtpTimer?.cancel();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _phoneOtpController.dispose();
    _emailOtpController.dispose();
    super.dispose();
  }

  void _fillTestData(Map<String, dynamic> data) {
    _nameController.text = data['full_name'];
    _phoneController.text = data['phone'];
    _emailController.text = data['email'] ?? '';
    _addressController.text = data['address'];
    _cityController.text = data['city'];
    _stateController.text = data['state'];
    _pincodeController.text = data['pincode'];
    
    setState(() {
      _selectedGender = data['gender'];
      _selectedScheme = data['scheme'];
      
      final parts = data['date_of_birth'].split('/');
      _selectedDate = DateTime(
        int.parse(parts[2]),
        int.parse(parts[1]),
        int.parse(parts[0]),
      );
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Form filled with: ${data['full_name']}'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _webImage = bytes;
      });
    }
  }

  Future<void> _pickDocument(String docType) async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        switch (docType) {
          case 'Aadhaar Card':
            _aadhaarDoc = bytes;
            _aadhaarOcrResult = null;
            break;
          case 'PAN Card':
            _panDoc = bytes;
            _panOcrResult = null;
            break;
          case 'Voter ID':
            _voterIdDoc = bytes;
            _voterIdOcrResult = null;
            break;
          case 'Ration Card':
            _rationCardDoc = bytes;
            _rationCardOcrResult = null;
            break;
        }
      });
    }
  }

  Future<void> _verifyDocumentWithOCR(String docType, Uint8List docData) async {
    setState(() => _isVerifyingDocument = true);
    
    try {
      final result = await _ocrService.verifyDocumentWithSupabase(docData, docType);
      
      setState(() {
        if (docType == 'Aadhaar Card') {
          _aadhaarOcrResult = result;
        } else if (docType == 'PAN Card') {
          _panOcrResult = result;
        } else if (docType == 'Voter ID') {
          _voterIdOcrResult = result;
        } else if (docType == 'Ration Card') {
          _rationCardOcrResult = result;
        }
        _isVerifyingDocument = false;
      });
      
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => DocumentVerificationDialog(
            documentType: docType,
            verificationResult: result,
          ),
        );
      }
      
    } catch (e) {
      setState(() => _isVerifyingDocument = false);
      _showError('Verification failed: $e');
    }
  }

  Future<void> _sendPhoneOTP() async {
    if (_phoneController.text.trim().length != 10) {
      _showError('Please enter a valid 10-digit phone number');
      return;
    }

    setState(() => _isSubmitting = true);
    
    final success = await _otpService.sendPhoneOTP(_phoneController.text.trim());
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      
      if (success) {
        setState(() {
          _phoneOtpSent = true;
          _phoneResendSeconds = 60;
        });
        
        _startPhoneTimer();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('OTP sent to ${_phoneController.text}'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showError('Failed to send OTP. Please try again.');
      }
    }
  }

  Future<void> _sendEmailOTP() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Please enter a valid email address');
      return;
    }

    setState(() => _isSubmitting = true);
    
    final success = await _otpService.sendEmailOTP(email);
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      
      if (success) {
        setState(() {
          _emailOtpSent = true;
          _emailResendSeconds = 60;
        });
        
        _startEmailTimer();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('OTP sent to $email'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showError('Failed to send OTP. Please try again.');
      }
    }
  }

  Future<void> _verifyPhoneOTP() async {
    final otp = _phoneOtpController.text.trim();
    if (otp.length != 6) {
      _showError('Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isSubmitting = true);
    
    final verified = await _otpService.verifyPhoneOTP(
      _phoneController.text.trim(),
      otp,
    );
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      
      if (verified) {
        setState(() {
          _phoneVerified = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text('Phone number verified successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showError('Invalid or expired OTP. Please try again.');
      }
    }
  }

  Future<void> _verifyEmailOTP() async {
    final otp = _emailOtpController.text.trim();
    if (otp.length != 6) {
      _showError('Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isSubmitting = true);
    
    final verified = await _otpService.verifyEmailOTP(
      _emailController.text.trim(),
      otp,
    );
    
    if (mounted) {
      setState(() => _isSubmitting = false);
      
      if (verified) {
        setState(() {
          _emailVerified = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text('Email verified successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showError('Invalid or expired OTP. Please try again.');
      }
    }
  }

  void _startPhoneTimer() {
    _phoneOtpTimer?.cancel();
    _phoneOtpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_phoneResendSeconds > 0) {
            _phoneResendSeconds--;
          } else {
            _phoneOtpTimer?.cancel();
          }
        });
      }
    });
  }

  void _startEmailTimer() {
    _emailOtpTimer?.cancel();
    _emailOtpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (_emailResendSeconds > 0) {
            _emailResendSeconds--;
          } else {
            _emailOtpTimer?.cancel();
          }
        });
      }
    });
  }

  bool _canSubmit() {
    // Check if phone is verified
    if (!_phoneVerified) return false;
    
    // Check if email needs verification
    if (_emailController.text.trim().isNotEmpty && !_emailVerified) {
      return false;
    }
    
    return true;
  }

  Future<void> _submitForm() async {
    if (!_canSubmit()) {
      _showError('Please verify your phone number and email (if provided) before submitting');
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_selectedDate == null ||
        _selectedGender == null ||
        _selectedScheme == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields')),
        );
      }
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final appId = 'APP${DateTime.now().millisecondsSinceEpoch}';

      final dob =
          '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';

      String? photoUrl;
      if (_webImage != null) {
        photoUrl = await _supabaseService.uploadPhoto(
          _webImage!,
          'beneficiary_$appId.jpg',
        );
      }

      String? aadhaarUrl;
      String? panUrl;
      String? voterIdUrl;
      String? rationCardUrl;

      if (_aadhaarDoc != null) {
        aadhaarUrl = await _supabaseService.uploadDocument(
          _aadhaarDoc!,
          'aadhaar_$appId.jpg',
          'aadhaar',
        );
      }
      if (_panDoc != null) {
        panUrl = await _supabaseService.uploadDocument(
          _panDoc!,
          'pan_$appId.jpg',
          'pan',
        );
      }
      if (_voterIdDoc != null) {
        voterIdUrl = await _supabaseService.uploadDocument(
          _voterIdDoc!,
          'voterid_$appId.jpg',
          'voterid',
        );
      }
      if (_rationCardDoc != null) {
        rationCardUrl = await _supabaseService.uploadDocument(
          _rationCardDoc!,
          'rationcard_$appId.jpg',
          'rationcard',
        );
      }

      final result = await _supabaseService.insertBeneficiary(
        applicationId: appId,
        fullName: _nameController.text.trim(),
        dateOfBirth: dob,
        gender: _selectedGender!,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
        scheme: _selectedScheme!,
        photoUrl: photoUrl,
        aadhaarUrl: aadhaarUrl,
        panUrl: panUrl,
        voterIdUrl: voterIdUrl,
        rationCardUrl: rationCardUrl,
      );

      if (mounted) {
        setState(() => _isSubmitting = false);

        if (result != null) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 30),
                  SizedBox(width: 10),
                  Text('Success!'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Registration submitted successfully!'),
                  const SizedBox(height: 15),
                  const Text('Application ID:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(appId,
                      style: TextStyle(
                          color: Colors.indigo.shade700,
                          fontSize: 16,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 10),
                  Text('Name: ${_nameController.text}'),
                  Text('Phone: ${_phoneController.text}'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        } else {
          _showError('Failed to submit. Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showError('Error: ${e.toString()}');
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beneficiary Registration'),
        backgroundColor: Colors.indigo.shade700,
        actions: [
          TestDataButton(
            onDataSelected: _fillTestData,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: Form(
              key: _formKey,
              child: IndexedStack(
                index: _currentStep,
                children: [
                  _buildPersonalInfoStep(),
                  _buildContactInfoStep(),
                  _buildPhotoUploadStep(),
                  _buildDocumentUploadStep(),
                  _buildVerificationStep(),
                ],
              ),
            ),
          ),
          _buildNavigationButtons(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: List.generate(5, (index) {
              return Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentStep >= index
                            ? Colors.indigo.shade700
                            : Colors.grey.shade300,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: _currentStep >= index
                                ? Colors.white
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    if (index < 4)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: _currentStep > index
                              ? Colors.indigo.shade700
                              : Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Personal', style: TextStyle(fontSize: 10)),
              Text('Contact', style: TextStyle(fontSize: 10)),
              Text('Photo', style: TextStyle(fontSize: 10)),
              Text('Documents', style: TextStyle(fontSize: 10)),
              Text('Verify', style: TextStyle(fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: Colors.indigo.shade700, size: 28),
              const SizedBox(width: 12),
              const Text('Personal Information',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Full Name *',
              hintText: 'Enter your full name',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Please enter your name' : null,
          ),
          const SizedBox(height: 16),
          
          InkWell(
            onTap: () => _selectDate(context),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: 'Date of Birth *',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.calendar_today),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
              child: Text(
                _selectedDate != null
                    ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                    : 'Select date of birth',
                style: TextStyle(
                    color: _selectedDate != null ? Colors.black : Colors.grey.shade600),
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          DropdownButtonFormField<String>(
            value: _selectedGender,
            decoration: InputDecoration(
              labelText: 'Gender *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            items: ['Male', 'Female', 'Other']
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) => setState(() => _selectedGender = v),
            hint: const Text('Select gender'),
          ),
          const SizedBox(height: 16),
          
          DropdownButtonFormField<String>(
            value: _selectedScheme,
            decoration: InputDecoration(
              labelText: 'Select Scheme *',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.article),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            items: _schemes
                .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 14))))
                .toList(),
            onChanged: (v) => setState(() => _selectedScheme = v),
            hint: const Text('Choose a government scheme'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contact_phone, color: Colors.indigo.shade700, size: 28),
              const SizedBox(width: 12),
              const Text('Contact Information',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          
          TextFormField(
            controller: _phoneController,
            decoration: InputDecoration(
              labelText: 'Phone Number *',
              hintText: '10-digit mobile number',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.phone),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            keyboardType: TextInputType.phone,
            maxLength: 10,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter phone number';
              if (v.length != 10) return 'Phone number must be 10 digits';
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email (Optional)',
              hintText: 'your.email@example.com',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.email),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 24),
          
          TextFormField(
            controller: _addressController,
            decoration: InputDecoration(
              labelText: 'Address *',
              hintText: 'House No., Street, Locality',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.home),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            maxLines: 3,
            validator: (v) =>
                v == null || v.isEmpty ? 'Please enter address' : null,
          ),
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    labelText: 'City *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _stateController,
                  decoration: InputDecoration(
                    labelText: 'State *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                  ),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          TextFormField(
            controller: _pincodeController,
            decoration: InputDecoration(
              labelText: 'PIN Code *',
              hintText: '6-digit PIN code',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.location_on),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
            keyboardType: TextInputType.number,
            maxLength: 6,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please enter PIN code';
              if (v.length != 6) return 'PIN code must be 6 digits';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoUploadStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.photo_camera, color: Colors.indigo.shade700, size: 28),
              const SizedBox(width: 12),
              const Text('Upload Your Photo',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.indigo.shade200, width: 2),
                borderRadius: BorderRadius.circular(16),
                color: Colors.indigo.shade50,
              ),
              child: _webImage != null
                  ? Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _webImage!,
                            height: 200,
                            width: 200,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.shade300),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
                              const SizedBox(width: 8),
                              const Text('Photo uploaded successfully!',
                                  style: TextStyle(fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Change Photo'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.indigo.shade700,
                            side: BorderSide(color: Colors.indigo.shade300),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Icon(Icons.cloud_upload, size: 80, color: Colors.indigo.shade300),
                        const SizedBox(height: 20),
                        const Text('Upload a clear photo of yourself',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text('JPG, PNG (Max 5MB)',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo_camera),
                          label: const Text('Choose Photo'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentUploadStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.description, color: Colors.indigo.shade700, size: 28),
              const SizedBox(width: 12),
              const Text('Upload ID Documents',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Upload at least one ID proof document',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(height: 24),
          
          _buildDocumentCard('Aadhaar Card', _aadhaarDoc, Icons.credit_card, _aadhaarOcrResult),
          const SizedBox(height: 16),
          _buildDocumentCard('PAN Card', _panDoc, Icons.account_balance_wallet, _panOcrResult),
          const SizedBox(height: 16),
          _buildDocumentCard('Voter ID', _voterIdDoc, Icons.how_to_vote, _voterIdOcrResult),
          const SizedBox(height: 16),
          _buildDocumentCard('Ration Card', _rationCardDoc, Icons.receipt_long, _rationCardOcrResult),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade300),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber.shade800, size: 20),
                    const SizedBox(width: 8),
                    Text('Document Upload Tips',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.amber.shade900)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildTipRow('Upload at least ONE document'),
                _buildTipRow('Use generated HTML documents for 100% verification'),
                _buildTipRow('Ensure document is clear and readable'),
                _buildTipRow('All corners should be visible'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: Colors.amber.shade700, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: TextStyle(fontSize: 13, color: Colors.amber.shade900)),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user, color: Colors.indigo.shade700, size: 28),
              const SizedBox(width: 12),
              const Text('Verify Contact Details',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Verify your phone and email before submission',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
          const SizedBox(height: 24),
          
          // Phone Verification Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _phoneVerified ? Colors.green.shade50 : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _phoneVerified ? Colors.green.shade300 : Colors.grey.shade300,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _phoneVerified ? Colors.green.shade100 : Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.phone,
                        color: _phoneVerified ? Colors.green.shade700 : Colors.blue.shade700,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Phone Number',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(_phoneController.text.isEmpty ? 'Not entered' : _phoneController.text,
                              style: TextStyle(color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                    if (_phoneVerified)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green.shade700,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.check, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text('Verified',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                  ],
                ),
                if (!_phoneVerified) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting || _phoneResendSeconds > 0
                          ? null
                          : _sendPhoneOTP,
                      icon: Icon(_phoneOtpSent ? Icons.refresh : Icons.send),
                      label: Text(_phoneOtpSent
                          ? 'Resend OTP${_phoneResendSeconds > 0 ? ' ($_phoneResendSeconds s)' : ''}'
                          : 'Send OTP'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
                if (_phoneOtpSent && !_phoneVerified) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneOtpController,
                    decoration: InputDecoration(
                      labelText: 'Enter OTP',
                      hintText: '6-digit OTP',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      prefixIcon: const Icon(Icons.lock),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _verifyPhoneOTP,
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Verify Phone OTP'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Email Verification Card (if email provided)
          if (_emailController.text.trim().isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _emailVerified ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _emailVerified ? Colors.green.shade300 : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _emailVerified ? Colors.green.shade100 : Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.email,
                          color: _emailVerified ? Colors.green.shade700 : Colors.purple.shade700,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Email Address',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(_emailController.text,
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (_emailVerified)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green.shade700,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.check, color: Colors.white, size: 16),
                              SizedBox(width: 4),
                              Text('Verified',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  if (!_emailVerified) ...[
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting || _emailResendSeconds > 0
                            ? null
                            : _sendEmailOTP,
                        icon: Icon(_emailOtpSent ? Icons.refresh : Icons.send),
                        label: Text(_emailOtpSent
                            ? 'Resend OTP${_emailResendSeconds > 0 ? ' ($_emailResendSeconds s)' : ''}'
                            : 'Send OTP'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_emailOtpSent && !_emailVerified) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailOtpController,
                      decoration: InputDecoration(
                        labelText: 'Enter Email OTP',
                        hintText: '6-digit OTP',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.lock),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _verifyEmailOTP,
                        icon: const Icon(Icons.check_circle),
                        label: const Text('Verify Email OTP'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          
          // Verification Status Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _canSubmit() ? Colors.green.shade50 : Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _canSubmit() ? Colors.green.shade300 : Colors.orange.shade300,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _canSubmit() ? Icons.check_circle : Icons.warning_amber,
                  color: _canSubmit() ? Colors.green.shade700 : Colors.orange.shade700,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _canSubmit()
                        ? 'All verifications complete! You can submit now.'
                        : 'Please verify your contact details to proceed with submission.',
                    style: TextStyle(
                      color: _canSubmit() ? Colors.green.shade900 : Colors.orange.shade900,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(String docType, Uint8List? docData, IconData icon, Map<String, dynamic>? ocrResult) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: docData != null ? Colors.green.shade300 : Colors.grey.shade300, width: 2),
        borderRadius: BorderRadius.circular(16),
        color: docData != null ? Colors.green.shade50 : Colors.white,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: docData != null ? Colors.green.shade100 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon,
                    color: docData != null ? Colors.green.shade700 : Colors.grey.shade600,
                    size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(docType,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          docData != null ? Icons.check_circle : Icons.cloud_upload,
                          size: 16,
                          color: docData != null ? Colors.green.shade700 : Colors.grey.shade600,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          docData != null ? 'Uploaded' : 'Not uploaded',
                          style: TextStyle(
                            color: docData != null ? Colors.green.shade700 : Colors.grey.shade600,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    if (ocrResult != null && ocrResult['verified'] == true) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.verified, size: 16, color: Colors.blue.shade700),
                          const SizedBox(width: 6),
                          Text(
                            'Verified with Database',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _pickDocument(docType),
                icon: Icon(docData != null ? Icons.refresh : Icons.upload_file,
                    size: 18),
                label: Text(docData != null ? 'Change' : 'Upload'),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      docData != null ? Colors.orange.shade400 : Colors.indigo.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          
          if (docData != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isVerifyingDocument
                    ? null
                    : () => _verifyDocumentWithOCR(docType, docData),
                icon: _isVerifyingDocument
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.document_scanner, size: 20),
                label: Text(_isVerifyingDocument
                    ? 'Verifying...'
                    : 'Verify with OCR'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blue.shade700,
                  side: BorderSide(color: Colors.blue.shade400, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_currentStep == 4 && !_canSubmit())
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade300, width: 2),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade700),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Please verify your phone number${_emailController.text.trim().isNotEmpty ? ' and email' : ''} before submitting',
                      style: TextStyle(
                        color: Colors.red.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              if (_currentStep > 0)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _currentStep--),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Previous'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: BorderSide(color: Colors.indigo.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                )
              else
                const Expanded(child: SizedBox()),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting || (_currentStep == 4 && !_canSubmit())
                      ? null
                      : (_currentStep < 4
                          ? () => setState(() => _currentStep++)
                          : _submitForm),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Icon(_currentStep < 4 ? Icons.arrow_forward : Icons.send),
                  label: Text(_isSubmitting
                      ? 'Submitting...'
                      : _currentStep < 4
                          ? 'Next'
                          : 'Submit Application'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _currentStep < 4 ? Colors.indigo.shade700 : Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}