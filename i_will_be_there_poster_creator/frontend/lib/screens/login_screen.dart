import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../main.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool loading = false;

  void _login() async {
    setState(() => loading = true);
    final api = ApiService();
    final res = await api.login(_email.text.trim(), _password.text.trim());
    setState(() => loading = false);
    if (res != null && res['token'] != null) {
      Provider.of<AppState>(context, listen: false).setToken(res['token']);
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      showDialog(context: context, builder: (_) => AlertDialog(title: Text('Login failed'), content: Text(res?['message'] ?? 'Unknown')));
    }
  }

  void _goRegister() {
    Navigator.pushNamed(context, '/dashboard'); // For MVP: allow skipping
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _email, decoration: InputDecoration(labelText: 'Email')),
            TextField(controller: _password, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            SizedBox(height: 20),
            ElevatedButton(onPressed: loading ? null : _login, child: Text(loading ? 'Logging...' : 'Login')),
            TextButton(onPressed: _goRegister, child: Text('Continue as demo (skip auth)'))
          ],
        ),
      ),
    );
  }
}
