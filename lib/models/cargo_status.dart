enum CargoStatus {
  registered('Бүртгүүлсэн'),
  arrivedAtWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedInUlaanbaatar('УБ-д ирсэн'),
  delivered('Олгосон');

  final String label;

  const CargoStatus(this.label);

  CargoStatus? get next {
    if (index == CargoStatus.values.length - 1) {
      return null;
    }

    return CargoStatus.values[index + 1];
  }

  static CargoStatus fromValue(String value) {
    return CargoStatus.values.firstWhere(
          (status) => status.name == value,
      orElse: () => CargoStatus.registered,
    );
  }
}