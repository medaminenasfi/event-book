import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _isRegister = false;
  bool _showOtp = false;

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (_isRegister) {
      await ApiService.instance.register(email, pass);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registered, check SMS/email for OTP')));
      setState(() => _showOtp = true);
      return;
    }

    final token = await ApiService.instance.login(email, pass);
    if (token != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      Navigator.of(context).pushReplacementNamed('/');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed')));
    }
  }

  Future<void> _verifyOtp() async {
    final email = _emailCtrl.text.trim();
    final code = _otpCtrl.text.trim();
    final ok = await ApiService.instance.verifyOtp(email, code);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verified, please login')));
      setState(() { _showOtp = false; _isRegister = false; });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('OTP invalid')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isRegister ? 'Register' : 'Login')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email')),
            TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            if (_showOtp) TextField(controller: _otpCtrl, decoration: InputDecoration(labelText: 'OTP')),
            SizedBox(height: 12),
            ElevatedButton(onPressed: _submit, child: Text(_isRegister ? 'Register' : 'Login')),
            if (_showOtp) ElevatedButton(onPressed: _verifyOtp, child: Text('Verify OTP')),
            TextButton(onPressed: () => setState(() => _isRegister = !_isRegister), child: Text(_isRegister ? 'Have account? Login' : 'No account? Register'))
          ],
        ),
      ),
    );
  }
}
