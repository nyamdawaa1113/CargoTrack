
import 'package:flutter_test/flutter_test.dart';

import 'package:cargo_track/core/constants/cargo_pricing.dart';
import 'package:cargo_track/core/validators/cargo_validators.dart';
import 'package:cargo_track/core/validators/auth_validators.dart';
import 'package:cargo_track/models/cargo_status.dart';
import 'package:cargo_track/models/user_role.dart';

void main() {
  group('Cargo Pricing Tests', () {
    test('1. 1 кг ачааны үнэ 3300₮ байх', () {
      expect(CargoPricing.calculatePrice(1), 3300);
    });

    test('2. 2.5 кг ачааны үнэ 8250₮ байх', () {
      expect(CargoPricing.calculatePrice(2.5), 8250);
    });

    test('3. 0.5 кг ачааны доод үнэ 3000₮ байх', () {
      expect(CargoPricing.calculatePrice(0.5), 3000);
    });

    test('4. 0 кг жин авахад ArgumentError үүсэх', () {
      expect(
            () => CargoPricing.calculatePrice(0),
        throwsArgumentError,
      );
    });

    test('5. 1000 кг-аас их жин авахад алдаа үүсэх', () {
      expect(
            () => CargoPricing.calculatePrice(1001),
        throwsArgumentError,
      );
    });
  });

  group('Cargo Status Tests', () {
    test('6. Бүртгүүлсэн төлөвийн дараагийн шат агуулах байх', () {
      expect(
        CargoStatus.registered.next,
        CargoStatus.arrivedAtWarehouse,
      );
    });

    test('7. Олгосон төлөвөөс цааш шилжих боломжгүй байх', () {
      expect(CargoStatus.delivered.next, isNull);
    });
  });

  group('Cargo Validator Tests', () {
    test('8. Зөв tracking code хүлээн авах', () {
      expect(
        CargoValidators.validateTrackingCode('ABC12345'),
        isNull,
      );
    });

    test('9. Буруу tracking code татгалзах', () {
      expect(
        CargoValidators.validateTrackingCode('ABC-123'),
        isNotNull,
      );
    });

    test('10. Зөв tracking code том үсгээр хувиргах', () {
      expect(
        CargoValidators.normalizeTrackingCode('abc12345'),
        'ABC12345',
      );
    });
  });

  group('Authentication Validator Tests', () {
    test('11. Зөв утасны дугаар хүлээн авах', () {
      expect(
        AuthValidators.validatePhone('99112233'),
        isNull,
      );
    });

    test('12. Буруу утасны дугаар татгалзах', () {
      expect(
        AuthValidators.validatePhone('50112233'),
        isNotNull,
      );
    });

    test('13. 6-аас урт нууц үг хүлээн авах', () {
      expect(
        AuthValidators.validatePassword('cargo123'),
        isNull,
      );
    });

    test('14. Богино нууц үг татгалзах', () {
      expect(
        AuthValidators.validatePassword('123'),
        isNotNull,
      );
    });
  });

  group('User Role Tests', () {
    test('15. Admin role зөв таних', () {
      expect(
        UserRole.fromValue('admin'),
        UserRole.admin,
      );
    });

    test('16. User role зөв таних', () {
      expect(
        UserRole.fromValue('user'),
        UserRole.user,
      );
    });

    test('17. Буруу role үед User эрхээр fallback хийх', () {
      expect(
        UserRole.fromValue('unknown'),
        UserRole.user,
      );
    });
  });
}
