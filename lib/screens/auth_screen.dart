import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart'; // Correct import path now

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;
  final _authService = AuthService();

  void _submit() async {
    setState(() => _isLoading = true);
    try {
      if (_isLogin) {
        await _authService.login(
            _emailController.text, _passwordController.text);
      } else {
        await _authService.signUp(_emailController.text,
            _passwordController.text, _nameController.text);
        await _authService.login(
            _emailController.text, _passwordController.text);
      }

      // Fixed async gap context error
      if (!mounted) return;
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('VOLT',
                style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2)),
            const SizedBox(height: 40),
            if (!_isLogin) ...[
              // Fixed curly brace/flow control warning for multiple widgets
              TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                      hintText: 'Full Name', border: OutlineInputBorder())),
              const SizedBox(height: 15),
            ],
            TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                    hintText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                    hintText: 'Password', border: OutlineInputBorder())),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isLogin ? 'Log In' : 'Sign Up',
                        style: const TextStyle(color: Colors.white)),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _isLogin = !_isLogin),
              child: Text(
                  _isLogin
                      ? 'Create an account'
                      : 'Already have an account? Log in',
                  style: const TextStyle(color: Colors.black)),
            ),
          ],
        ),
      ),
    );
  }
}
