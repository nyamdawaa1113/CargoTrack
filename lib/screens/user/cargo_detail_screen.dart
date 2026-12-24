
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cargo_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cargo_provider.dart';

class CargoDetailScreen extends StatefulWidget {
  final CargoModel cargo;

  const CargoDetailScreen({
    super.key,
    required this.cargo,
  });

  @override
  State<CargoDetailScreen> createState() =>
      _CargoDetailScreenState();
}

class _CargoDetailScreenState extends State<CargoDetailScreen> {
  late CargoModel _cargo;

  @override
  void initState() {
    super.initState();
    _cargo = widget.cargo;
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    return '${local.year}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  // Тайлбар засах
  Future<void> _editDescription() async {
    final formKey = GlobalKey<FormState>();
    String description = _cargo.description;

    final newDescription = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Барааны тайлбар засах'),
          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: _cargo.description,
              maxLines: 3,
              maxLength: 300,
              decoration: const InputDecoration(
                hintText: 'Барааны тайлбар',
                border: OutlineInputBorder(gapPadding: 0),
              ),
              onChanged: (value) {
                description = value;
              },
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Тайлбар хоосон байж болохгүй';
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Болих'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    description.trim(),
                  );
                }
              },
              child: const Text('Хадгалах'),
            ),
          ],
        );
      },
    );

    if (newDescription == null || !mounted) return;

    final user = context.read<AuthProvider>().user;

    if (user == null) return;

    final provider = context.read<CargoProvider>();

    final success = await provider.updateCargo(
      cargoId: _cargo.id,
      userId: user.id,
      description: newDescription,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _cargo = _cargo.copyWith(
          description: newDescription,
        );
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Тайлбар амжилттай шинэчлэгдлээ.'
              : provider.error ?? 'Засах үед алдаа гарлаа.',
        ),
      ),
    );
  }

  // Ачаа устгах
  Future<void> _deleteCargo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ачаа устгах уу?'),
          content: Text(
            '${_cargo.trackingCode} кодтой ачааг устгах гэж байна.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Болих'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Устгах'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final user = context.read<AuthProvider>().user;

    if (user == null) return;

    final provider = context.read<CargoProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final success = await provider.deleteCargo(
      cargoId: _cargo.id,
      userId: user.id,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Ачаа амжилттай устгагдлаа.'),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            provider.error ?? 'Устгах үед алдаа гарлаа.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ачааны дэлгэрэнгүй'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 65,
              color: Color(0xFF2364AA),
            ),

            const SizedBox(height: 16),

            Text(
              _cargo.trackingCode,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            // Ачааны мэдээлэл
            _InfoCard(
              title: 'Ачааны мэдээлэл',
              children: [
                _InfoRow(
                  label: 'Трак код',
                  value: _cargo.trackingCode,
                ),
                _InfoRow(
                  label: 'Барааны тайлбар',
                  value: _cargo.description,
                ),
                _InfoRow(
                  label: 'Төлөв',
                  value: _cargo.status.label,
                ),
                _InfoRow(
                  label: 'Жин',
                  value: _cargo.weightKg == null
                      ? 'Бүртгэгдээгүй'
                      : '${_cargo.weightKg} кг',
                ),
                _InfoRow(
                  label: 'Төлбөр',
                  value: _cargo.price == null
                      ? 'Тооцоологдоогүй'
                      : '${_cargo.price} ₮',
                ),
                _InfoRow(
                  label: 'Бүртгэсэн огноо',
                  value: _formatDate(_cargo.createdAt),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Төлөвийн түүх
            _InfoCard(
              title: 'Төлөвийн түүх',
              children: [
                if (_cargo.history.isEmpty)
                  const Text('Түүх бүртгэгдээгүй байна.')
                else
                  ..._cargo.history.reversed.map(
                        (item) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.check_circle_outline,
                        color: Color(0xFF2364AA),
                      ),
                      title: Text(item.status.label),
                      subtitle: Text(
                        _formatDate(item.changedAt),
                      ),
                    ),
                  ),
              ],
            ),

            // Засах, устгах үйлдэл
            if (_cargo.canEdit) ...[
              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: _editDescription,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Тайлбар засах'),
              ),

              const SizedBox(height: 10),

              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
                onPressed: _deleteCargo,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Ачаа устгах'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Мэдээллийн карт
class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }
}

// Мэдээллийн мөр
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
