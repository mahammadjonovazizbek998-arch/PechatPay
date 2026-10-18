import 'package:flutter_test/flutter_test.dart';
import 'package:pechat_pay/logon/bottom_navigation_bar/bottom_navigation_bar_cubit.dart';

void main() {
  group('Comprehensive Cubits Tests', () {
    test('BottomNavigationBarCubit initial state', () {
      final cubit = BottomNavigationBarCubit();
      expect(cubit.state.currentIndex, 0);
      cubit.close();
    });
  });
}
