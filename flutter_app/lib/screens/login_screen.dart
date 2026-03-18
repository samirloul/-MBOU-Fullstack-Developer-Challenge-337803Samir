import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_app/services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegistering = false;
  final _nameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final api = Provider.of<ApiService>(context, listen: false);
      try {
        if (_isRegistering) {
          await api.register(
            _nameController.text,
            _emailController.text,
            _passwordController.text,
            _confirmPasswordController.text,
          );
        } else {
          await api.login(_emailController.text, _passwordController.text);
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isRegistering ? 'Registreren' : 'Inloggen')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (_isRegistering)
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Naam'),
                  validator: (v) => v!.isEmpty ? 'Naam is verplicht' : null,
                ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v!.isEmpty ? 'Email is verplicht' : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Wachtwoord'),
                obscureText: true,
                validator: (v) => v!.isEmpty ? 'Wachtwoord is verplicht' : null,
              ),
              if (_isRegistering)
                TextFormField(
                  controller: _confirmPasswordController,
                  decoration: const InputDecoration(labelText: 'Bevestig Wachtwoord'),
                  obscureText: true,
                  validator: (v) => v != _passwordController.text ? 'Wachtwoorden komen niet overeen' : null,
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(_isRegistering ? 'Registreren' : 'Inloggen'),
              ),
              TextButton(
                onPressed: () => setState(() => _isRegistering = !_isRegistering),
                child: Text(_isRegistering ? 'Al een account? Log in' : 'Geen account? Registreer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
