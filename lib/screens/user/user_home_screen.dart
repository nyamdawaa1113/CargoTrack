import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/cargo_model.dart';
import '../../models/cargo_status.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cargo_provider.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  late Stream<List<CargoModel>> _cargoStream;

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthProvider>().user;

    _cargoStream = user == null
        ? Stream.value(<CargoModel>[])
        : context.read<CargoProvider>().watchMyCargos(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CargoTrack'),
        actions: [
          IconButton(
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Гарах',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/user/add-cargo'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Сайн байна уу, ${user?.name ?? ''}!',
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Таны бүртгүүлсэн ачаанууд',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            Expanded(
              child: StreamBuilder<List<CargoModel>>(
                stream: _cargoStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text('Ачааны мэдээлэл ачаалж чадсангүй.'),
                    );
                  }

                  final cargos = snapshot.data ?? [];

                  if (cargos.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 65,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text('Одоогоор бүртгэлтэй ачаа алга.'),
                          SizedBox(height: 6),
                          Text(
                            'Ачаа нэмэх товчийг ашиглана уу.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      16, 0, 16, 90,
                    ),
                    itemCount: cargos.length,
                    itemBuilder: (context, index) {
                      final cargo = cargos[index];

                      return _CargoCard(cargo: cargo);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CargoCard extends StatelessWidget {
  final CargoModel cargo;

  const _CargoCard({required this.cargo});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.push(
            '/user/cargo-detail',
            extra: cargo,
          );
        },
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
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 10),
              Text(cargo.description),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _StatusLabel(status: cargo.status),
                  Text(
                    cargo.price == null
                        ? 'Жинлэгдээгүй'
                        : '${cargo.price} ₮',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  final CargoStatus status;

  const _StatusLabel({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          color: Color(0xFF2364AA),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}