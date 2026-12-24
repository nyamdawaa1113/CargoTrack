import 'package:flutter/material.dart';

import '../data/repositories/cargo_repository.dart';
import '../models/cargo_model.dart';

class CargoProvider extends ChangeNotifier {
  final CargoRepository _repository;

  CargoProvider(this._repository);

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Хэрэглэгчийн өөрийн ачаа
  Stream<List<CargoModel>> watchMyCargos(String userId) {
    return _repository.watchUserCargos(userId);
  }

  // Админы бүх ачаа
  Stream<List<CargoModel>> watchAllCargos() {
    return _repository.watchAllCargos();
  }

  // Ачаа нэмэх
  Future<bool> addCargo({
    required String userId,
    required String trackingCode,
    required String description,
  }) {
    return _execute(() {
      return _repository.addCargo(
        userId: userId,
        trackingCode: trackingCode,
        description: description,
      );
    });
  }

  // Ачааны тайлбар засах
  Future<bool> updateCargo({
    required String cargoId,
    required String userId,
    required String description,
  }) {
    return _execute(() {
      return _repository.updateDescription(
        cargoId: cargoId,
        userId: userId,
        description: description,
      );
    });
  }

  // Ачаа устгах
  Future<bool> deleteCargo({
    required String cargoId,
    required String userId,
  }) {
    return _execute(() {
      return _repository.deleteCargo(
        cargoId: cargoId,
        userId: userId,
      );
    });
  }

  Future<bool> registerWeight({
    required String cargoId,
    required double weightKg,
  }) {
    return _execute(() {
      return _repository.registerWeight(
        cargoId: cargoId,
        weightKg: weightKg,
      );
    });
  }

  Future<bool> advanceStatus(String cargoId) {
    return _execute(() {
      return _repository.advanceStatus(cargoId);
    });
  }

  Future<bool> _execute(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}