
import 'cargo_status.dart';
import 'cargo_history_model.dart';

class CargoModel {
  final String id;
  final String userId;
  final String ownerName;
  final String ownerPhone;
  final String trackingCode;
  final String description;
  final CargoStatus status;
  final double? weightKg;
  final int? price;
  final DateTime createdAt;
  final List<CargoHistoryModel> history;

  const CargoModel({
    required this.id,
    required this.userId,
    this.ownerName = '',
    this.ownerPhone = '',
    required this.trackingCode,
    required this.description,
    required this.status,
    this.weightKg,
    this.price,
    required this.createdAt,
    this.history = const [],
  });

  bool get canEdit => status == CargoStatus.registered;

  CargoModel copyWith({
    String? trackingCode,
    String? description,
    String? ownerName,
    String? ownerPhone,
    CargoStatus? status,
    double? weightKg,
    int? price,
    List<CargoHistoryModel>? history,
  }) {
    return CargoModel(
      id: id,
      userId: userId,
      ownerName: ownerName ?? this.ownerName,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      trackingCode: trackingCode ?? this.trackingCode,
      description: description ?? this.description,
      status: status ?? this.status,
      weightKg: weightKg ?? this.weightKg,
      price: price ?? this.price,
      createdAt: createdAt,
      history: history ?? this.history,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'trackingCode': trackingCode,
      'description': description,
      'status': status.name,
      'weightKg': weightKg,
      'price': price,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'history': history.map((item) => item.toMap()).toList(),
    };
  }

  factory CargoModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return CargoModel(
      id: id,
      userId: map['userId'] as String,
      ownerName: map['ownerName'] as String? ?? '',
      ownerPhone: map['ownerPhone'] as String? ?? '',
      trackingCode: map['trackingCode'] as String,
      description: map['description'] as String,
      status: CargoStatus.fromValue(
        map['status'] as String,
      ),
      weightKg: (map['weightKg'] as num?)?.toDouble(),
      price: (map['price'] as num?)?.toInt(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num).toInt(),
      ),
      history: (map['history'] as List<dynamic>? ?? [])
          .map(
            (item) => CargoHistoryModel.fromMap(
          Map<String, dynamic>.from(item as Map),
        ),
      )
          .toList(),
    );
  }
}
