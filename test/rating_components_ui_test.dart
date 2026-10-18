import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pechat_pay/logon/dashboard/dashboard_cubit.dart';
import 'package:pechat_pay/presentation/presentation/componets/rating_components/all_time_unpaid_pechats.dart';
import 'package:pechat_pay/presentation/presentation/componets/rating_components/conterin_widget.dart';
import 'package:pechat_pay/presentation/presentation/componets/rating_components/pay_conterin_widget.dart';

void main() {
  testWidgets('Rating components UI test with safe null handling', (WidgetTester tester) async {
    final cubit = DashboardCubit();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  AllTimeUnpaidPechats(),
                  ConterinWidget(),
                  PayConterinWidget(),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(AllTimeUnpaidPechats), findsOneWidget);
    expect(find.byType(ConterinWidget), findsOneWidget);
    expect(find.byType(PayConterinWidget), findsOneWidget);

    cubit.close();
  });
}
