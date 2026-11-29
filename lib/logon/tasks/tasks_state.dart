part of 'tasks_cubit.dart';

@immutable
sealed class TasksState {
  final String value;
  final bool rapidOperations;
  final bool hidingData;
  final int? selectedIndex;
  final DriverDetailData? driverDetailData;
  final int number;
  final int unpaidPechatsSum;
  final DriverHistoryResponse? driverHistoryResponse;
  final bool type;
  final List<ChipModel> chip;
  final DriverNoactiveResponse? driversPage;
  final File? image;
  final bool debt;
  final DebtHistoryResponse? debtHistoryResponse;
  final bool isDebt;

  const TasksState({
    required this.value,
    required this.rapidOperations,
    required this.hidingData,
    required this.number,
    required this.selectedIndex,
    required this.driverDetailData,
    required this.unpaidPechatsSum,
    required this.driverHistoryResponse,
    required this.type,
    required this.chip,
    required this.driversPage,
    required this.image,
    required this.debt,
    required this.debtHistoryResponse,
    required this.isDebt,
  });
}

final class TasksInitial extends TasksState {
  const TasksInitial({
    required super.value,
    required super.rapidOperations,
    required super.hidingData,
    required super.number,
    required super.selectedIndex,
    required super.driverDetailData,
    required super.unpaidPechatsSum,
    required super.driverHistoryResponse,
    required super.type,
    required super.chip,
    required super.driversPage,
    required super.image,
    required super.debt,
    required super.debtHistoryResponse,
    required super.isDebt,
  });
}

final class TasksFinish extends TasksState {
  const TasksFinish({
    required super.value,
    required super.hidingData,
    required super.rapidOperations,
    required super.number,
    required super.selectedIndex,
    required super.driverDetailData,
    required super.unpaidPechatsSum,
    required super.driverHistoryResponse,
    required super.type,
    required super.chip,
    required super.driversPage,
    required super.image,
    required super.debt,
    required super.debtHistoryResponse,
    required super.isDebt,
  });
}

final class TasksLoding extends TasksState {
  const TasksLoding({
    required super.value,
    required super.hidingData,
    required super.rapidOperations,
    required super.number,
    required super.selectedIndex,
    required super.driverDetailData,
    required super.driverHistoryResponse,
    required super.unpaidPechatsSum,
    required super.type,
    required super.chip,
    required super.driversPage,
    required super.image,
    required super.debt,
    required super.debtHistoryResponse,
    required super.isDebt,
  });
}

final class TasksError extends TasksState {
  final TokenErorrModel tokenErorrModel;

  const TasksError({
    required super.value,
    required super.hidingData,
    required super.rapidOperations,
    required super.number,
    required super.selectedIndex,
    required super.driverDetailData,
    required super.unpaidPechatsSum,
    required super.driverHistoryResponse,
    required super.type,
    required super.chip,
    required super.driversPage,
    required this.tokenErorrModel,
    required super.image,
    required super.debt,
    required super.debtHistoryResponse,
    required super.isDebt,
  });
}

final class TasksLightLoad extends TasksState {
  const TasksLightLoad({
    required super.value,
    required super.hidingData,
    required super.rapidOperations,
    required super.number,
    required super.selectedIndex,
    required super.driverDetailData,
    required super.driverHistoryResponse,
    required super.unpaidPechatsSum,
    required super.type,
    required super.chip,
    required super.driversPage,
    required super.image,
    required super.debt,
    required super.debtHistoryResponse,
    required super.isDebt,
  });
}
