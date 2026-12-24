import 'dart:math';

class CargoPricing {
  static const int studentCodeLastDigit = 8;

  static const int ratePerKg =
      2500 + (100 * studentCodeLastDigit);

  static const int minimumPrice = 3000;

  static int calculatePrice(double weightKg) {
    if (weightKg <= 0 || weightKg > 1000) {
      throw ArgumentError('Жин 0-ээс их, 1000 кг хүртэл байна.');
    }

    return max(
      minimumPrice,
      (weightKg * ratePerKg).round(),
    ).toInt();
  }
}