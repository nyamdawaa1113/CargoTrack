
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../core/validators/auth_validators.dart';

const _normalBorder = OutlineInputBorder(
  gapPadding: 0,
  borderSide: BorderSide(
    color: Color(0xFF64748B),
    width: 1.2,
  ),
);

const _focusedBorder = OutlineInputBorder(
  gapPadding: 0,
  borderSide: BorderSide(
    color: Color(0xFF2364AA),
    width: 1.8,
  ),
);

const _errorBorder = OutlineInputBorder(
  gapPadding: 0,
  borderSide: BorderSide(
    color: Colors.red,
    width: 1.2,
  ),
);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _decoration({
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      floatingLabelBehavior: FloatingLabelBehavior.never,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      border: _normalBorder,
      enabledBorder: _normalBorder,
      focusedBorder: _focusedBorder,
      errorBorder: _errorBorder,
      focusedErrorBorder: _errorBorder,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    await auth.signIn(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.error!),
        ),
      );

      auth.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.local_shipping_rounded,
                    size: 75,
                    color: Color(0xFF2364AA),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'CargoTrack',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF183B65),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Ачаагаа хялбархан хянаарай',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Утасны дугаар
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 8,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: AuthValidators.validatePhone,
                    decoration: _decoration(
                      hint: 'Утасны дугаар',
                      icon: Icons.phone_outlined,
                    ).copyWith(counterText: ''),
                  ),

                  const SizedBox(height: 18),

                  // Нууц үг
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: AuthValidators.validatePassword,
                    decoration: _decoration(
                      hint: 'Нууц үг',
                      icon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Нэвтрэх товч
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _login,
                      child: auth.isLoading
                          ? const CircularProgressIndicator()
                          : const Text('НЭВТРЭХ'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: () => context.go('/register'),
                    child: const Text(
                      'Бүртгэлгүй юу? Бүртгүүлэх',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
