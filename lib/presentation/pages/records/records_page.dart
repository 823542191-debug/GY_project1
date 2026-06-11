import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/period_record.dart';
import '../../viewmodels/home_view_model.dart';
import '../../viewmodels/period_view_model.dart';
import '../../widgets/warm_card.dart';

class RecordsPage extends ConsumerWidget {
  const RecordsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(todayWaterRecordsProvider);
    final periodRecords = ref.watch(periodRecordsProvider);
    final periodState = ref.watch(periodViewModelProvider);
    final home = ref.read(homeViewModelProvider.notifier);

    ref.listen(periodViewModelProvider, (previous, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败：${next.error}')),
        );
      }
      if (previous?.isLoading == true && next.hasValue) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('生理期记录已更新')),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('记录')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todayWaterRecordsProvider);
          await ref.read(homeViewModelProvider.notifier).load();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            WarmCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '快速记录喝水',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _waterButton(context, ref, home, 100),
                      _waterButton(context, ref, home, 200),
                      _waterButton(context, ref, home, 300),
                      _waterButton(context, ref, home, 500),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            periodRecords.when(
              loading: () => const WarmCard(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => WarmCard(
                child: Text('生理期记录读取失败：$error'),
              ),
              data: (items) => _PeriodRecordCard(
                records: items,
                isSaving: periodState.isLoading,
                onRecordStart: () => _pickPeriodStart(context, ref),
                onRecordEnd: () => _pickPeriodEnd(context, ref, items),
              ),
            ),
            const SizedBox(height: 12),
            records.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Text('读取失败：$error'),
              data: (items) {
                if (items.isEmpty) {
                  return const WarmCard(child: Text('今天还没有喝水记录'));
                }
                return Column(
                  children: items.map((record) {
                    return WarmCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFFFE3EE),
                          child: Icon(Icons.water_drop),
                        ),
                        title: Text('${record.amountMl} ml'),
                        subtitle: Text(AppDateUtils.time(record.recordedAt)),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickPeriodStart(BuildContext context, WidgetRef ref) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 730)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      locale: const Locale('zh', 'CN'),
    );
    if (picked != null) {
      await ref.read(periodViewModelProvider.notifier).recordStart(picked);
    }
  }

  Future<void> _pickPeriodEnd(
    BuildContext context,
    WidgetRef ref,
    List<PeriodRecord> records,
  ) async {
    if (records.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先记录生理期开始日期')),
      );
      return;
    }
    final latest = records.first;
    final initialDate = DateTime.now().isBefore(latest.startDate)
        ? latest.startDate
        : DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: latest.startDate,
      lastDate: latest.startDate.add(const Duration(days: 30)),
      locale: const Locale('zh', 'CN'),
    );
    if (picked != null) {
      await ref.read(periodViewModelProvider.notifier).recordEnd(picked);
    }
  }

  Widget _waterButton(
    BuildContext context,
    WidgetRef ref,
    HomeViewModel home,
    int amount,
  ) {
    return FilledButton.tonalIcon(
      onPressed: () async {
        await home.addWater(amount);
        ref.invalidate(todayWaterRecordsProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('已记录 $amount ml')),
          );
        }
      },
      icon: const Icon(Icons.add),
      label: Text('$amount ml'),
    );
  }
}

class _PeriodRecordCard extends StatelessWidget {
  const _PeriodRecordCard({
    required this.records,
    required this.isSaving,
    required this.onRecordStart,
    required this.onRecordEnd,
  });

  final List<PeriodRecord> records;
  final bool isSaving;
  final VoidCallback onRecordStart;
  final VoidCallback onRecordEnd;

  @override
  Widget build(BuildContext context) {
    final latest = records.isEmpty ? null : records.first;
    return WarmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '生理期记录',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          if (latest == null)
            const Text('还没有生理期记录')
          else ...<Widget>[
            _line('开始日期', AppDateUtils.shortDate(latest.startDate)),
            _line(
              '结束日期',
              latest.endDate == null
                  ? '未选择，默认 ${AppDateUtils.shortDate(latest.effectiveEndDate)}'
                  : AppDateUtils.shortDate(latest.endDate!),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.tonalIcon(
                onPressed: isSaving ? null : onRecordStart,
                icon: const Icon(Icons.play_arrow),
                label: const Text('选择开始日期'),
              ),
              OutlinedButton.icon(
                onPressed: isSaving ? null : onRecordEnd,
                icon: const Icon(Icons.stop),
                label: const Text('选择结束日期'),
              ),
            ],
          ),
          if (records.length > 1) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              '最近记录',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            ...records.take(3).map((record) {
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${AppDateUtils.shortDate(record.startDate)} 至 ${AppDateUtils.shortDate(record.effectiveEndDate)}',
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          SizedBox(width: 76, child: Text(label)),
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
