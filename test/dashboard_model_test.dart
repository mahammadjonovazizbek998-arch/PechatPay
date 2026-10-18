import 'package:flutter_test/flutter_test.dart';
import 'package:pechat_pay/data/dashboar_model/all_dashboar_model.dart';

void main() {
  group('StatsResponse Model Tests', () {
    test('FromJson should parse correctly', () {
      final jsonMap = {
        "message": "Success",
        "data": {
          "date": null,
          "summary": {
            "count": 10,
            "summa": 100000,
            "unique_drivers_count": 5,
            "payment_count": 2,
            "payment_pechat_count": 3,
            "payment_summa": 20000,
            "payment_unique_drivers_count": 1
          },
          "all_time_unpaid_pechats": {"count": 1, "summa": 10000},
          "previous": null,
          "shift_1": {
            "count": 5,
            "summa": 50000,
            "unique_drivers_count": 3,
            "payment_count": 1,
            "payment_pechat_count": 2,
            "payment_summa": 10000,
            "payment_unique_drivers_count": 1
          },
          "shift_2": {
            "count": 5,
            "summa": 50000,
            "unique_drivers_count": 3,
            "payment_count": 1,
            "payment_pechat_count": 1,
            "payment_summa": 10000,
            "payment_unique_drivers_count": 1
          },
          "pechat_trend": [],
          "payment_trend": [],
          "top_drivers": []
        }
      };

      final statsResponse = StatsResponse.fromJson(jsonMap);
      expect(statsResponse.message, "Success");
      expect(statsResponse.data.summary.count, 10);
      expect(statsResponse.data.summary.summa, 100000);
      expect(statsResponse.data.shift1?.count, 5);
    });
  });
}
