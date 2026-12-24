
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/cargo_model.dart';
import '../../models/cargo_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cargo_provider.dart';
import '../../core/constants/cargo_pricing.dart';


const adminBorder = OutlineInputBorder(
  gapPadding: 0,
  borderSide: BorderSide(
    color: Color(0xFF475569),
    width: 1.5,
  ),
);

const adminFocusedBorder = OutlineInputBorder(
  gapPadding: 0,
  borderSide: BorderSide(
    color: Color(0xFF2364AA),
    width: 2,
  ),
);

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final _searchController = TextEditingController();

  late Stream<List<CargoModel>> _cargoStream;

  CargoStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _cargoStream = context.read<CargoProvider>().watchAllCargos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    final d = date.toLocal();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  List<CargoModel> _filterCargos(List<CargoModel> cargos) {
    final query = _searchController.text.trim().toLowerCase();

    return cargos.where((cargo) {
      final matchesSearch =
          cargo.trackingCode.toLowerCase().contains(query) ||
              cargo.ownerPhone.toLowerCase().contains(query);

      final matchesStatus =
          _selectedStatus == null ||
              cargo.status == _selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> _registerWeight(CargoModel cargo) async {
    String weightText = '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ачааны жин бүртгэх'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Трак код: ${cargo.trackingCode}'),
              const SizedBox(height: 16),
              TextField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  weightText = value;
                },
                decoration: const InputDecoration(
                  hintText: 'Жин оруулна уу',
                  suffixText: 'кг',
                  border: OutlineInputBorder(gapPadding: 0),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Тариф: ${CargoPricing.ratePerKg} ₮ / кг',
                style: const TextStyle(color: Colors.grey),
              ),
              const Text(
                'Доод төлбөр: 3000 ₮',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Болих'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, weightText);
              },
              child: const Text('Бүртгэх'),
            ),
          ],
        );
      },
    );

    if (result == null || !mounted) return;

    final weight = double.tryParse(
      result.trim().replaceAll(',', '.'),
    );

    if (weight == null || weight <= 0 || weight > 1000) {
      _showMessage('Жин 0-ээс их, 1000 кг хүртэл байх ёстой.');
      return;
    }

    final provider = context.read<CargoProvider>();

    final success = await provider.registerWeight(
      cargoId: cargo.id,
      weightKg: weight,
    );

    if (!mounted) return;

    if (success) {
      final price = CargoPricing.calculatePrice(weight);
      _showMessage('Жин бүртгэгдлээ. Нийт үнэ: $price ₮');
    } else {
      _showMessage(provider.error ?? 'Жин бүртгэж чадсангүй.');
    }
  }

  Future<void> _advanceStatus(CargoModel cargo) async {
    final provider = context.read<CargoProvider>();

    final success = await provider.advanceStatus(cargo.id);

    if (!mounted) return;

    if (success) {
      _showMessage('Төлөв амжилттай шинэчлэгдлээ.');
    } else {
      _showMessage(provider.error ?? 'Төлөв өөрчилж чадсангүй.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildStatistics(List<CargoModel> cargos) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: CargoStatus.values.map((status) {
        final count = cargos
            .where((cargo) => cargo.status == status)
            .length;

        return Chip(
          label: Text('${status.label}: $count'),
          backgroundColor: const Color(0xFFE8F1FC),
          side: BorderSide.none,
        );
      }).toList(),
    );
  }

  Widget _buildCargoCard(CargoModel cargo) {
    final nextStatus = cargo.status.next;

    final needsWeight =
        cargo.status == CargoStatus.arrivedAtWarehouse &&
            cargo.weightKg == null;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  color: Color(0xFF2364AA),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    cargo.trackingCode,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  _formatDate(cargo.createdAt),
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              'Эзэн: ${cargo.ownerName.isEmpty ? "Мэдээлэлгүй" : cargo.ownerName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            Text('Утас: ${cargo.ownerPhone}'),
            const SizedBox(height: 5),
            Text('Бараа: ${cargo.description}'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(cargo.status.label),
                  backgroundColor: const Color(0xFFE8F1FC),
                  side: BorderSide.none,
                ),
                Chip(
                  label: Text(
                    cargo.weightKg == null
                        ? 'Жингүй'
                        : '${cargo.weightKg} кг',
                  ),
                  side: BorderSide.none,
                ),
                Chip(
                  label: Text(
                    cargo.price == null
                        ? 'Үнэ тооцоолоогүй'
                        : '${cargo.price} ₮',
                  ),
                  side: BorderSide.none,
                ),
              ],
            ),
            if (needsWeight) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _registerWeight(cargo),
                  icon: const Icon(Icons.scale_outlined),
                  label: const Text('ЖИН БҮРТГЭХ'),
                ),
              ),
            ],
            if (nextStatus != null && !needsWeight) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _advanceStatus(cargo),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Төлөвийг урагшлуулах'),
                ),
              ),
            ],
            if (needsWeight)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Жин бүртгэсний дараа тээвэрлэлтийн төлөвт шилжүүлнэ.',
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 12,
                  ),
                ),
              ),
            if (cargo.status == CargoStatus.delivered)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Ачаа эзэнд олгогдсон.',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CargoTrack Admin'),
        actions: [
          IconButton(
            onPressed: () async {
              await auth.signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Гарах',
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<CargoModel>>(
          stream: _cargoStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Ачааны мэдээлэл ачаалж чадсангүй.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final allCargos = snapshot.data ?? [];
            final cargos = _filterCargos(allCargos);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ачааны удирдлага',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Нийт бүртгэлтэй ачаа: ${allCargos.length}'),
                      const SizedBox(height: 14),

                      _buildStatistics(allCargos),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Трак код эсвэл эзний утсаар хайх',
                          prefixIcon: Icon(Icons.search),
                          border: adminBorder,
                          enabledBorder: adminBorder,
                          focusedBorder: adminFocusedBorder,
                        ),
                      ),

                      const SizedBox(height: 12),

                      DropdownButtonFormField<CargoStatus?>(
                        initialValue: _selectedStatus,
                        decoration: const InputDecoration(
                          hintText: 'Төлвөөр шүүх',
                          floatingLabelBehavior: FloatingLabelBehavior.never,
                          border: adminBorder,
                          enabledBorder: adminBorder,
                          focusedBorder: adminFocusedBorder,
                        ),
                        items: [
                          const DropdownMenuItem<CargoStatus?>(
                            value: null,
                            child: Text('Бүх төлөв'),
                          ),
                          ...CargoStatus.values.map((status) {
                            return DropdownMenuItem<CargoStatus?>(
                              value: status,
                              child: Text(status.label),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                Expanded(
                  child: cargos.isEmpty
                      ? const Center(
                    child: Text(
                      'Хайлтад тохирох ачаа олдсонгүй.',
                    ),
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cargos.length,
                    itemBuilder: (context, index) {
                      return _buildCargoCard(cargos[index]);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
