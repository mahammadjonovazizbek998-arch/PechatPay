import 'package:flutter_test/flutter_test.dart';
import 'package:pechat_pay/data/driver_model/pechat.dart';
import 'package:pechat_pay/data/token_model/token_model.dart';

void main() {
  group('Comprehensive Models Tests', () {
    test('TokenModelApiUserModel parsing', () {
      final json = {
        "id": 1,
        "name": "Test Branch",
        "phone": "+998901234567",
        "role": "admin",
        "shift_1_start": "08:00",
        "shift_1_end": "18:00",
        "shift_2_start": "18:00",
        "shift_2_end": "06:00",
        "stamp_price": 20000,
        "stamp_pause_hours": 2
      };

      final user = TokenModelApiUserModel.formJson(json);
      expect(user.id, 1);
      expect(user.name, "Test Branch");
      expect(user.shift1Start, "08:00");
    });

    test('PechatCreateResponse parsing', () {
      final json = {
        "message": "Pechat yaratildi",
        "data": {"id": 100}
      };

      final res = PechatCreateResponse.fromJson(json);
      expect(res.message, "Pechat yaratildi");
    });
  });
}
