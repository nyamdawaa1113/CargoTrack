
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/cargo_model.dart';
import '../../models/cargo_status.dart';
import '../../models/cargo_history_model.dart';
import '../../core/constants/cargo_pricing.dart';
import '../../core/validators/cargo_validators.dart';

class CargoRepository {
  final FirebaseFirestore _firestore;

  CargoRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _cargos =>
      _firestore.collection('cargos');

  // Ачаа бүртгэх
  Future<void> addCargo({
    required String userId,
    required String trackingCode,
    required String description,
  }) async {
    final code =
    CargoValidators.normalizeTrackingCode(trackingCode);

    final userDoc = await _firestore
        .collection('users')
        .doc(userId)
        .get();

    if (!userDoc.exists || userDoc.data() == null) {
      throw Exception('Хэрэглэгчийн мэдээлэл олдсонгүй.');
    }

    final userData = userDoc.data()!;

    final now = DateTime.now();

    final cargo = CargoModel(
      id: code,
      userId: userId,
      ownerName: userData['name'] as String,
      ownerPhone: userData['phone'] as String,
      trackingCode: code,
      description: description.trim(),
      status: CargoStatus.registered,
      createdAt: now,
      history: [
        CargoHistoryModel(
          status: CargoStatus.registered,
          changedAt: now,
        ),
      ],
    );

    final reference = _cargos.doc(code);

    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(reference);

      if (existing.exists) {
        throw Exception('Энэ трак код бүртгэлтэй байна.');
      }

      transaction.set(reference, cargo.toMap());
    });
  }

  // Хэрэглэгчийн ачааны жагсаалт
  Stream<List<CargoModel>> watchUserCargos(String userId) {
    return _cargos
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final cargos = snapshot.docs
          .map((doc) => CargoModel.fromMap(doc.id, doc.data()))
          .toList();

      cargos.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return cargos;
    });
  }

  // Админы бүх ачаа
  Stream<List<CargoModel>> watchAllCargos() {
    return _cargos.snapshots().map((snapshot) {
      final cargos = snapshot.docs
          .map((doc) => CargoModel.fromMap(doc.id, doc.data()))
          .toList();

      cargos.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
      );

      return cargos;
    });
  }

  // Ачааны тайлбар засах
  Future<void> updateDescription({
    required String cargoId,
    required String userId,
    required String description,
  }) async {
    final reference = _cargos.doc(cargoId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw Exception('Ачаа олдсонгүй.');
      }

      final cargo = CargoModel.fromMap(
        snapshot.id,
        snapshot.data()!,
      );

      if (cargo.userId != userId ||
          cargo.status != CargoStatus.registered) {
        throw Exception('Энэ ачааг засах боломжгүй.');
      }

      if (description.trim().isEmpty) {
        throw Exception('Тайлбар хоосон байж болохгүй.');
      }

      transaction.update(reference, {
        'description': description.trim(),
      });
    });
  }

  // Ачаа устгах
  Future<void> deleteCargo({
    required String cargoId,
    required String userId,
  }) async {
    final reference = _cargos.doc(cargoId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw Exception('Ачаа олдсонгүй.');
      }

      final cargo = CargoModel.fromMap(
        snapshot.id,
        snapshot.data()!,
      );

      if (cargo.userId != userId ||
          cargo.status != CargoStatus.registered) {
        throw Exception('Энэ ачааг устгах боломжгүй.');
      }

      transaction.delete(reference);
    });
  }

  // Админ жин бүртгэх
  Future<void> registerWeight({
    required String cargoId,
    required double weightKg,
  }) async {
    if (weightKg <= 0 || weightKg > 1000) {
      throw ArgumentError(
        'Жин 0-ээс их, 1000 кг хүртэл байна.',
      );
    }

    final reference = _cargos.doc(cargoId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw Exception('Ачаа олдсонгүй.');
      }

      final cargo = CargoModel.fromMap(
        snapshot.id,
        snapshot.data()!,
      );

      if (cargo.status != CargoStatus.arrivedAtWarehouse) {
        throw Exception(
          'Ачаа агуулахад ирсэн төлөвтэй байх ёстой.',
        );
      }

      if (cargo.weightKg != null) {
        throw Exception('Энэ ачааны жин бүртгэгдсэн байна.');
      }

      final price = CargoPricing.calculatePrice(weightKg);

      transaction.update(reference, {
        'weightKg': weightKg,
        'price': price,
      });
    });
  }

  // Төлөвийг дараагийн шат руу шилжүүлэх
  Future<void> advanceStatus(String cargoId) async {
    final reference = _cargos.doc(cargoId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);

      if (!snapshot.exists) {
        throw Exception('Ачаа олдсонгүй.');
      }

      final cargo = CargoModel.fromMap(
        snapshot.id,
        snapshot.data()!,
      );

      final nextStatus = cargo.status.next;

      if (nextStatus == null) {
        throw Exception('Ачаа аль хэдийн олгогдсон байна.');
      }

      if (nextStatus == CargoStatus.inTransit &&
          (cargo.weightKg == null || cargo.price == null)) {
        throw Exception('Эхлээд ачааны жинг бүртгэнэ үү.');
      }

      final updatedHistory = [
        ...cargo.history,
        CargoHistoryModel(
          status: nextStatus,
          changedAt: DateTime.now(),
        ),
      ];

      transaction.update(reference, {
        'status': nextStatus.name,
        'history': updatedHistory
            .map((item) => item.toMap())
            .toList(),
      });
    });
  }
}
