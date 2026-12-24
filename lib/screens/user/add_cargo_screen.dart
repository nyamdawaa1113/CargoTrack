import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cargo_provider.dart';
import '../../core/validators/cargo_validators.dart';

class AddCargoScreen extends StatefulWidget {
  const AddCargoScreen({super.key});

  @override
  State<AddCargoScreen> createState() => _AddCargoScreenState();
}

class _AddCargoScreenState extends State<AddCargoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _trackingController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _trackingController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final cargoProvider = context.read<CargoProvider>();

    final success = await cargoProvider.addCargo(
      userId: user.id,
      trackingCode: _trackingController.text,
      description: _descriptionController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ачаа амжилттай бүртгэгдлээ')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cargoProvider.error ?? 'Алдаа гарлаа'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CargoProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ачаа бүртгүүлэх'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 65,
                color: Color(0xFF2364AA),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _trackingController,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(
                    RegExp(r'[a-zA-Z0-9]'),
                  ),
                  UpperCaseTextFormatter(),
                ],
                maxLength: 20,
                validator: CargoValidators.validateTrackingCode,
                decoration: const InputDecoration(
                  hintText: 'Жишээ: ABC12345678',
                  prefixIcon: Icon(Icons.qr_code),
                  border: OutlineInputBorder(
                    gapPadding: 0,
                  ),
                  counterText: '',
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                maxLength: 300,
                validator: CargoValidators.validateDescription,
                decoration: const InputDecoration(
                  hintText: 'Барааны тайлбар',
                  prefixIcon: Icon(Icons.description_outlined),
                  border: OutlineInputBorder(
                    gapPadding: 0,
                  ),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: provider.isLoading ? null : _submit,
                  child: provider.isLoading
                      ? const CircularProgressIndicator()
                      : const Text('АЧАА БҮРТГҮҮЛЭХ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    return newValue.copyWith(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}