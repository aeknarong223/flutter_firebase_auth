import 'package:flutter/material.dart';
import '../service/auth_service.dart';

class PhoneLoginScreen extends StatefulWidget {
  final AuthService auth;
  PhoneLoginScreen({required this.auth});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  String? _verificationId;
  bool _isLoading = false;
  bool _codeSent = false;
  String _errorMessage = '';

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOTP() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    await widget.auth.verifyPhoneNumber(
      phoneNumber: _phoneController.text,
      onCodeSent: (verificationId) {
        setState(() {
          _verificationId = verificationId;
          _codeSent = true;
          _isLoading = false;
        });
      },
      onError: (error) {
        setState(() {
          _errorMessage = error;
          _isLoading = false;
        });
      },
    );
  }

  Future<void> _verifyOTP() async {
    if (_verificationId == null) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      await widget.auth.signInWithOTP(
        verificationId: _verificationId!,
        otp: _otpController.text,
      );
      // Login success - กลับไปหน้า AuthScreen แล้ว authStateChanges จะพาไป HomeScreen
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'OTP ไม่ถูกต้อง';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('เข้าสู่ระบบด้วยเบอร์โทร'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: _isLoading
            ? Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        _errorMessage,
                        style: TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    ),
                  if (!_codeSent) ...[
                    // ขั้นตอน 1: กรอกเบอร์โทร
                    TextField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: 'เบอร์โทรศัพท์',
                        hintText: '+66812345678',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _sendOTP,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text('ส่งรหัส OTP'),
                        ),
                      ),
                    ),
                  ] else ...[
                    // ขั้นตอน 2: กรอก OTP
                    Text(
                      'ส่งรหัส OTP ไปที่ ${_phoneController.text}',
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 20),
                    TextField(
                      controller: _otpController,
                      decoration: InputDecoration(
                        labelText: 'รหัส OTP',
                        hintText: '123456',
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                    ),
                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _verifyOTP,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text('ยืนยัน OTP'),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _codeSent = false;
                          _otpController.clear();
                        });
                      },
                      child: Text('เปลี่ยนเบอร์โทร'),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}