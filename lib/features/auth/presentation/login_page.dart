import 'package:flutter/material.dart';
import 'package:video/core/network/api_exception.dart';
import 'package:video/core/theme/app_colors.dart';
import 'package:video/core/widgets/primary_button.dart';
import 'package:video/features/auth/data/auth_service.dart';
import 'package:video/features/auth/presentation/widgets/login_field.dart';
import 'package:video/features/home/presentation/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    if (username.isEmpty) {
      _showMessage('Ulanyjy adyňyz girizilmeli!');
      return;
    }
    if (password.isEmpty) {
      _showMessage('Parolyňyz girizilmeli!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _authService.login(username, password);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(builder: (_) => const HomePage()),
        (_) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage(e.message, isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message, style: const TextStyle(color: Colors.white)),
          backgroundColor: isError ? Colors.red : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.loginBackground,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            children: [
              Image.asset('assets/4.jpg', width: double.infinity),
              const SizedBox(height: 10),
              const Text(
                'Girmek',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              LoginField(
                controller: _usernameController,
                hintText: 'Ulanyjy ady',
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),
              LoginField(
                controller: _passwordController,
                hintText: 'Parol',
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 2),
                child: PrimaryButton(
                  label: 'Girmek',
                  isLoading: _isLoading,
                  onPressed: _login,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
