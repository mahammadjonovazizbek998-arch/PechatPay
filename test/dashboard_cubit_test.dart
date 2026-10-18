import 'package:flutter_test/flutter_test.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_cubit.dart';

void main() {
  group('DashboardCubit Tests', () {
    test('Cubit should initialize successfully', () {
      final cubit = DashboardCubit();
      expect(cubit, isNotNull);
      expect(cubit.state, isNotNull);
      cubit.close();
    });
  });
}
