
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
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

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    await auth.register(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!)),
      );
      auth.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүртгүүлэх'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.person_add_alt_1,
                  size: 65,
                  color: Color(0xFF2364AA),
                ),
                const SizedBox(height: 28),

                // Нэр
                TextFormField(
                  controller: _nameController,
                  validator: AuthValidators.validateName,
                  decoration: _decoration(
                    hint: 'Таны нэр',
                    icon: Icons.person_outline,
                  ),
                ),

                const SizedBox(height: 16),

                // Утас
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

                const SizedBox(height: 16),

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

                // Бүртгүүлэх товч
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _register,
                    child: auth.isLoading
                        ? const CircularProgressIndicator()
                        : const Text('БҮРТГҮҮЛЭХ'),
                  ),
                ),

                const SizedBox(height: 12),

                TextButton(
                  onPressed: () => context.go('/login'),
                  child: const Text(
                    'Бүртгэлтэй юу? Нэвтрэх',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
