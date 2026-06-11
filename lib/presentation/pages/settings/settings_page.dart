import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as permissions;

import '../../../domain/entities/app_settings.dart';
import '../../../domain/usecases/calculate_water_plan.dart';
import '../../providers/app_providers.dart';
import '../../viewmodels/settings_view_model.dart';
import '../../widgets/warm_card.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('读取失败：$error')),
        data: (value) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: <Widget>[
            WarmCard(
              child: Column(
                children: <Widget>[
                  _switchTile(
                    value,
                    ref,
                    title: '喝水提醒',
                    subtitle: CalculateWaterPlan.reminderTimes.join('  '),
                    icon: Icons.water_drop_outlined,
                    current: value.waterReminderEnabled,
                    apply: (settings, enabled) =>
                        settings.copyWith(waterReminderEnabled: enabled),
                  ),
                  _switchTile(
                    value,
                    ref,
                    title: '生理期提醒',
                    subtitle: '月经前3天和当天提醒',
                    icon: Icons.favorite_border,
                    current: value.periodReminderEnabled,
                    apply: (settings, enabled) =>
                        settings.copyWith(periodReminderEnabled: enabled),
                  ),
                  _switchTile(
                    value,
                    ref,
                    title: '天气与降温提醒',
                    subtitle: '每天20:00检查明天天气',
                    icon: Icons.cloud_outlined,
                    current: value.weatherReminderEnabled,
                    apply: (settings, enabled) =>
                        settings.copyWith(weatherReminderEnabled: enabled),
                  ),
                  _switchTile(
                    value,
                    ref,
                    title: '熬夜提醒',
                    subtitle:
                        '${value.lateNightHour.toString().padLeft(2, '0')}:${value.lateNightMinute.toString().padLeft(2, '0')} 到点提醒，持续使用会再次提醒',
                    icon: Icons.bedtime_outlined,
                    current: value.lateNightReminderEnabled,
                    apply: (settings, enabled) =>
                        settings.copyWith(lateNightReminderEnabled: enabled),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            WarmCard(
              child: Column(
                children: <Widget>[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('熬夜提醒时间'),
                    trailing: Text(
                      '${value.lateNightHour.toString().padLeft(2, '0')}:${value.lateNightMinute.toString().padLeft(2, '0')}',
                    ),
                    onTap: () => _pickLateNightTime(context, ref, value),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('申请定位权限'),
                    subtitle: const Text('用于获取当前位置天气'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Geolocator.requestPermission();
                      await permissions.Permission.locationAlways.request();
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.app_settings_alt_outlined),
                    title: const Text('打开使用情况权限'),
                    subtitle: const Text('用于检测23:30后的持续使用'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => ref
                        .read(usageMonitorServiceProvider)
                        .openUsagePermissionSettings(),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('重新申请通知权限'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => ref
                        .read(notificationServiceProvider)
                        .requestPermissions(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchTile(
    AppSettings settings,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool current,
    required AppSettings Function(AppSettings settings, bool enabled) apply,
  }) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: current,
      onChanged: (enabled) {
        ref.read(settingsViewModelProvider.notifier).save(
              apply(settings, enabled),
            );
      },
    );
  }

  Future<void> _pickLateNightTime(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.lateNightHour,
        minute: settings.lateNightMinute,
      ),
    );
    if (picked != null) {
      await ref.read(settingsViewModelProvider.notifier).save(
            settings.copyWith(
              lateNightHour: picked.hour,
              lateNightMinute: picked.minute,
            ),
          );
    }
  }
}
