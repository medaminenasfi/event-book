import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter a valid email')));
      return;
    }
    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password must be at least 6 characters')));
      return;
    }

    setState(() => _loading = true);
    if (_isRegister) {
      final ok = await ApiService.instance.register(name, email, pass);
      if (ok) {
        // Auto-login after successful registration (skip OTP for now)
        final token = await ApiService.instance.login(email, pass);
        setState(() => _loading = false);
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
                await prefs.setString('user_email', email);
                // Save name when registering
                if (_isRegister && name.isNotEmpty) {
                  await prefs.setString('user_name', name);
                }
              await ApiService.instance.syncLocalTickets();
              Navigator.of(context).pushReplacementNamed('/');
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registered but auto-login failed')));
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration failed')));
      }
      return;
    }

    final token = await ApiService.instance.login(email, pass);
    setState(() => _loading = false);
    if (token != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      // attempt to sync any local tickets now that we're authenticated
          await prefs.setString('user_email', email);
          await ApiService.instance.syncLocalTickets();
      Navigator.of(context).pushReplacementNamed('/');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed')));
    }
  }

  // OTP verification removed: registration auto-logins for now

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isRegister ? 'Register' : 'Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isRegister) TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Name')),
                  SizedBox(height: 8),
                  TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email')),
                  SizedBox(height: 8),
                  TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
                  SizedBox(height: 8),
                  SizedBox(height: 16),
                  _loading
                      ? CircularProgressIndicator()
                      : Column(
                          children: [
                            ElevatedButton(onPressed: _submit, child: Text(_isRegister ? 'Register' : 'Login')),
                            SizedBox(height: 8),
                            TextButton(onPressed: () => setState(() => _isRegister = !_isRegister), child: Text(_isRegister ? 'Have account? Login' : 'No account? Register'))
                          ],
                        )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
