import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

class OTPService {
  final supabase = Supabase.instance.client;
  
  // Store OTP temporarily (in production, use Supabase functions or backend)
  static final Map<String, String> _otpStore = {};
  static final Map<String, DateTime> _otpExpiry = {};
  
  // Generate 6-digit OTP
  String _generateOTP() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }
  
  // Send OTP to Phone (SMS)
  // Note: For actual SMS, you'll need a service like Twilio, MSG91, or AWS SNS
  Future<bool> sendPhoneOTP(String phoneNumber) async {
    try {
      // Generate OTP
      final otp = _generateOTP();
      
      // Store OTP with expiry (5 minutes)
      _otpStore['phone_$phoneNumber'] = otp;
      _otpExpiry['phone_$phoneNumber'] = DateTime.now().add(Duration(minutes: 5));
      
      // TODO: Integrate with SMS service
      // For now, we'll just print it (for development)
      print('📱 Phone OTP for $phoneNumber: $otp');
      
      // In production, call SMS API here:
      // await _sendSMS(phoneNumber, 'Your OTP is: $otp');
      
      return true;
    } catch (e) {
      print('Error sending phone OTP: $e');
      return false;
    }
  }
  
  // Send OTP to Email using Supabase
  Future<bool> sendEmailOTP(String email) async {
    try {
      // Generate OTP
      final otp = _generateOTP();
      
      // Store OTP with expiry (5 minutes)
      _otpStore['email_$email'] = otp;
      _otpExpiry['email_$email'] = DateTime.now().add(Duration(minutes: 5));
      
      print('📧 Email OTP for $email: $otp');
      
      // Option 1: Use Supabase Edge Function to send email
      // You need to create an edge function for this
      /*
      await supabase.functions.invoke('send-otp-email', 
        body: {
          'email': email,
          'otp': otp,
        }
      );
      */
      
      // Option 2: Store in Supabase table and trigger email via webhook
      await supabase.from('otp_requests').insert({
        'email': email,
        'otp': otp,
        'type': 'email',
        'expires_at': DateTime.now().add(Duration(minutes: 5)).toIso8601String(),
      });
      
      return true;
    } catch (e) {
      print('Error sending email OTP: $e');
      return false;
    }
  }
  
  // Verify Phone OTP
  Future<bool> verifyPhoneOTP(String phoneNumber, String otp) async {
    try {
      final key = 'phone_$phoneNumber';
      
      // Check if OTP exists
      if (!_otpStore.containsKey(key)) {
        print('OTP not found');
        return false;
      }
      
      // Check if OTP is expired
      if (_otpExpiry[key]!.isBefore(DateTime.now())) {
        print('OTP expired');
        _otpStore.remove(key);
        _otpExpiry.remove(key);
        return false;
      }
      
      // Verify OTP
      if (_otpStore[key] == otp) {
        // OTP is correct, remove it
        _otpStore.remove(key);
        _otpExpiry.remove(key);
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error verifying phone OTP: $e');
      return false;
    }
  }
  
  // Verify Email OTP
  Future<bool> verifyEmailOTP(String email, String otp) async {
    try {
      final key = 'email_$email';
      
      // Check if OTP exists
      if (!_otpStore.containsKey(key)) {
        print('OTP not found');
        return false;
      }
      
      // Check if OTP is expired
      if (_otpExpiry[key]!.isBefore(DateTime.now())) {
        print('OTP expired');
        _otpStore.remove(key);
        _otpExpiry.remove(key);
        return false;
      }
      
      // Verify OTP
      if (_otpStore[key] == otp) {
        // OTP is correct, remove it
        _otpStore.remove(key);
        _otpExpiry.remove(key);
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error verifying email OTP: $e');
      return false;
    }
  }
  
  // Get remaining time for OTP
  Duration? getRemainingTime(String identifier, String type) {
    final key = '${type}_$identifier';
    if (_otpExpiry.containsKey(key)) {
      final expiry = _otpExpiry[key]!;
      if (expiry.isAfter(DateTime.now())) {
        return expiry.difference(DateTime.now());
      }
    }
    return null;
  }
  
  // Resend OTP
  Future<bool> resendOTP(String identifier, String type) async {
    if (type == 'phone') {
      return await sendPhoneOTP(identifier);
    } else {
      return await sendEmailOTP(identifier);
    }
  }
}