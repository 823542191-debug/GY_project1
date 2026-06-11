import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/date_utils.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/menstrual_cycle.dart';
import '../../domain/entities/period_record.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/weather_info.dart';
import '../../domain/repositories/care_repository.dart';
import '../../domain/repositories/weather_repository.dart';
import '../providers/app_providers.dart';

class HomeState {
  const HomeState({
    required this.profile,
    required this.cycle,
    required this.settings,
    required this.todayWaterMl,
    this.latestPeriodRecord,
    this.weather,
  });

  final UserProfile? profile;
  final MenstrualCycle? cycle;
  final AppSettings settings;
  final int todayWaterMl;
  final PeriodRecord? latestPeriodRecord;
  final WeatherInfo? weather;
}

class HomeViewModel extends StateNotifier<AsyncValue<HomeState>> {
  HomeViewModel(this._careRepository, this._weatherRepository)
      : super(const AsyncValue.loading()) {
    load();
  }

  final CareRepository _careRepository;
  final WeatherRepository _weatherRepository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final profile = await _careRepository.getUserProfile();
      final cycle = await _careRepository.getMenstrualCycle();
      final latestPeriodRecord = await _careRepository.getLatestPeriodRecord();
      final settings = await _careRepository.getSettings();
      final water = await _careRepository.getWaterTotalForDay(DateTime.now());
      WeatherInfo? weather;
      try {
        weather = await _weatherRepository.getCurrentLocationWeather();
      } catch (_) {
        weather = null;
      }
      state = AsyncValue.data(
        HomeState(
          profile: profile,
          cycle: cycle,
          settings: settings,
          todayWaterMl: water,
          latestPeriodRecord: latestPeriodRecord,
          weather: weather,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addWater(int amountMl) async {
    await _careRepository.addWaterRecord(amountMl, DateTime.now());
    final current = state.valueOrNull;
    if (current == null) {
      await load();
      return;
    }
    state = AsyncValue.data(
      HomeState(
        profile: current.profile,
        cycle: current.cycle,
        settings: current.settings,
        todayWaterMl: await _careRepository.getWaterTotalForDay(DateTime.now()),
        latestPeriodRecord: current.latestPeriodRecord,
        weather: current.weather,
      ),
    );
  }

  String nextPeriodText() {
    final cycle = state.valueOrNull?.cycle;
    if (cycle == null) {
      return '未设置';
    }
    final days = cycle.daysUntilNextPeriod(DateTime.now());
    return '还有 $days 天';
  }

  double waterProgress() {
    final value = state.valueOrNull;
    final goal = value?.profile?.dailyWaterGoalMl ?? 1;
    return (value?.todayWaterMl ?? 0) / goal;
  }
}

final homeViewModelProvider =
    StateNotifierProvider<HomeViewModel, AsyncValue<HomeState>>((ref) {
  return HomeViewModel(
    ref.watch(careRepositoryProvider),
    ref.watch(weatherRepositoryProvider),
  );
});

final weekWaterTotalsProvider = FutureProvider<List<int>>((ref) async {
  final repository = ref.watch(careRepositoryProvider);
  final today = DateTime.now();
  final result = <int>[];
  for (var i = 6; i >= 0; i--) {
    result.add(
      await repository.getWaterTotalForDay(today.subtract(Duration(days: i))),
    );
  }
  return result;
});

final todayWaterRecordsProvider = FutureProvider((ref) async {
  final repository = ref.watch(careRepositoryProvider);
  final now = DateTime.now();
  return repository.getWaterRecords(
    AppDateUtils.startOfDay(now),
    AppDateUtils.endOfDay(now),
  );
});

final periodRecordsProvider = FutureProvider((ref) async {
  final repository = ref.watch(careRepositoryProvider);
  return repository.getPeriodRecords();
});
