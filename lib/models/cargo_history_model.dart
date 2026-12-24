import 'cargo_status.dart';

class CargoHistoryModel {
  final CargoStatus status;
  final DateTime changedAt;

  const CargoHistoryModel({
    required this.status,
    required this.changedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'status': status.name,
      'changedAt': changedAt.millisecondsSinceEpoch,
    };
  }

  factory CargoHistoryModel.fromMap(
      Map<String, dynamic> map,
      ) {
    return CargoHistoryModel(
      status: CargoStatus.fromValue(
        map['status'] as String,
      ),
      changedAt: DateTime.fromMillisecondsSinceEpoch(
        map['changedAt'] as int,
      ),
    );
  }
}