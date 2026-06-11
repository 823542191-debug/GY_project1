import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/menstrual_cycle.dart';
import '../../../domain/entities/period_record.dart';
import '../../../domain/entities/weather_info.dart';
import '../../viewmodels/home_view_model.dart';
import '../../widgets/warm_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final viewModel = ref.read(homeViewModelProvider.notifier);

    return RefreshIndicator(
      onRefresh: viewModel.load,
      child: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[Text('加载失败：$error')],
        ),
        data: (data) {
          final goal = data.profile?.dailyWaterGoalMl ?? 0;
          final progress = goal == 0 ? 0.0 : data.todayWaterMl / goal;
          final cycle = data.cycle;
          final latestPeriod = data.latestPeriodRecord;
          final weather = data.weather;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: <Widget>[
              Text(
                '今天是${AppDateUtils.monthDay(DateTime.now())}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF4E2D37),
                    ),
              ),
              const SizedBox(height: 16),
              WarmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _cardTitle(Icons.water_drop, '今日喝水进度'),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      minHeight: 10,
                      value: progress.clamp(0.0, 1.0),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 10),
                    Text('${data.todayWaterMl} / $goal ml'),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        FilledButton.tonalIcon(
                          onPressed: () => viewModel.addWater(200),
                          icon: const Icon(Icons.add),
                          label: const Text('200ml'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => viewModel.addWater(300),
                          icon: const Icon(Icons.add),
                          label: const Text('300ml'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WarmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _cardTitle(Icons.favorite, '距离生理期'),
                    const SizedBox(height: 8),
                    Text(
                      _periodTitle(cycle, latestPeriod),
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (cycle != null &&
                        latestPeriod?.isActiveOn(DateTime.now()) != true)
                      Text(
                        '预计 ${AppDateUtils.shortDate(cycle.nextPeriodStart(DateTime.now()))}',
                      ),
                    if (latestPeriod?.isActiveOn(DateTime.now()) == true)
                      Text(
                        '预计 ${AppDateUtils.shortDate(latestPeriod!.effectiveEndDate)} 结束',
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WarmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _cardTitle(Icons.cloud_outlined, '今日天气'),
                    const SizedBox(height: 8),
                    Text(
                      weather == null
                          ? '暂未获取到天气，请检查定位权限'
                          : '当前位置：${weather.locationName}\n'
                              '${weather.currentTemperature.toStringAsFixed(1)}℃，明日降雨概率 ${weather.tomorrowRainProbability}%',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WarmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _cardTitle(Icons.local_florist_outlined, '温馨提醒'),
                    const SizedBox(height: 8),
                    Text(_warmReminder(data.todayWaterMl, goal, weather)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _cardTitle(IconData icon, String title) {
    return Row(
      children: <Widget>[
        Icon(icon, color: const Color(0xFFE96D9C)),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }

  String _warmReminder(int water, int goal, WeatherInfo? weather) {
    if (weather?.shouldBringUmbrella == true) {
      return '明天可能下雨，出门记得带伞☔';
    }
    if (goal > 0 && water < goal * 0.5) {
      return '今天喝水还不多，慢慢补一点就好❤️';
    }
    return '今天也要好好照顾自己❤️';
  }

  String _periodTitle(MenstrualCycle? cycle, PeriodRecord? latestPeriod) {
    if (latestPeriod?.isActiveOn(DateTime.now()) == true) {
      return '经期中';
    }
    if (cycle == null) {
      return '未设置';
    }
    return '还有 ${cycle.daysUntilNextPeriod(DateTime.now())} 天';
  }
}
