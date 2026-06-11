import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../viewmodels/home_view_model.dart';
import '../../widgets/warm_card.dart';

class StatisticsPage extends ConsumerWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekTotals = ref.watch(weekWaterTotalsProvider);
    final home = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('统计')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: <Widget>[
          WarmCard(
            child: weekTotals.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text('统计失败：$error'),
              data: (totals) {
                final maxValue = totals.fold<int>(
                  1,
                  (max, value) => value > max ? value : max,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '近7日喝水统计',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 160,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(totals.length, (index) {
                          final day = DateTime.now().subtract(
                            Duration(days: totals.length - 1 - index),
                          );
                          final height = 120 * totals[index] / maxValue;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    '${totals[index]}',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                  const SizedBox(height: 6),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    height: height.clamp(8, 120).toDouble(),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE96D9C),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    AppDateUtils.monthDay(day)
                                        .replaceAll('月', '/')
                                        .replaceAll('日', ''),
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          home.when(
            loading: () => const SizedBox.shrink(),
            error: (error, stackTrace) => Text('周期读取失败：$error'),
            data: (data) {
              final cycle = data.cycle;
              if (cycle == null) {
                return const WarmCard(child: Text('还未设置生理期信息'));
              }
              final now = DateTime.now();
              return WarmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '生理期预测',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    _line(
                      '下次月经',
                      AppDateUtils.shortDate(cycle.nextPeriodStart(now)),
                    ),
                    _line(
                      '排卵日',
                      AppDateUtils.shortDate(cycle.ovulationDate(now)),
                    ),
                    _line(
                      '排卵期',
                      '${AppDateUtils.shortDate(cycle.fertileWindowStart(now))} 至 ${AppDateUtils.shortDate(cycle.fertileWindowEnd(now))}',
                    ),
                    _line('安全期', '排卵期之外为相对安全期'),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          SizedBox(width: 78, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
