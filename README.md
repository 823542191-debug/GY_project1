# GY的小助手

私人安卓端恋爱关怀 APP，使用 Flutter + SQLite + Riverpod + Workmanager 实现。所有数据仅保存在本机，不需要服务器、登录或注册。

## 功能

- 智能喝水提醒：按 `体重 * 35ml` 计算每日目标，默认 08:00 到 20:00 每 2 小时提醒一次。
- 生理期管理：记录最近一次月经开始日期、平均周期和经期长度，预测下次月经、排卵期、安全期。
- 天气预报提醒：定位当前位置，调用 Open-Meteo API 获取天气，20:00 检查明日降雨概率。
- 降温提醒：20:00 对比今天和明天最低温，降温超过 5℃ 推送提醒。
- 熬夜提醒：使用 UsageStatsManager 检测 23:30 后是否连续活跃超过 30 分钟。

## 项目结构

```text
lib/
  core/
    database/              SQLite 初始化与表结构
    notifications/         flutter_local_notifications 封装
    tasks/                 workmanager 后台任务与使用时长检测
    theme/                 Material3 粉色主题
    utils/                 日期格式化工具
  data/
    datasources/local/     本地 SQLite 数据源
    datasources/remote/    Open-Meteo API 客户端
    models/                数据模型与 SQLite map 转换
    repositories/          仓库实现
  domain/
    entities/              业务实体
    repositories/          仓库抽象
    usecases/              喝水计划计算
  presentation/
    pages/                 首页、记录、统计、设置、首次填写
    providers/             Riverpod 依赖注入
    viewmodels/            MVVM 状态与动作
    widgets/               通用 UI 组件
```

## 依赖

主要依赖见 `pubspec.yaml`：

- `flutter_riverpod`
- `sqflite`
- `path`
- `http`
- `intl`
- `geolocator`
- `permission_handler`
- `flutter_local_notifications` 21.x
- `timezone`
- `workmanager` 0.9.x
- `usage_stats`

## SQLite 设计

`user_profile`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | INTEGER | 固定为 1 |
| gender | TEXT | 性别 |
| age | INTEGER | 年龄 |
| height_cm | REAL | 身高 |
| weight_kg | REAL | 体重 |
| created_at | TEXT | 创建时间 |

`menstrual_cycle`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | INTEGER | 固定为 1 |
| last_period_start | TEXT | 最近一次开始日期 |
| average_cycle_days | INTEGER | 平均周期，默认 28 |
| period_length_days | INTEGER | 经期持续天数 |

`water_records`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | INTEGER | 自增主键 |
| amount_ml | INTEGER | 喝水量 |
| recorded_at | TEXT | 记录时间 |

`period_records`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | INTEGER | 自增主键 |
| start_date | TEXT | 生理期开始日期 |
| end_date | TEXT | 生理期结束日期，可为空 |
| created_at | TEXT | 创建时间 |

`end_date` 为空时，应用按 `start_date + 7天` 自动计算实际结束日期。

`app_settings`

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | INTEGER | 固定为 1 |
| water_reminder_enabled | INTEGER | 喝水提醒 |
| period_reminder_enabled | INTEGER | 生理期提醒 |
| weather_reminder_enabled | INTEGER | 天气提醒 |
| late_night_reminder_enabled | INTEGER | 熬夜提醒 |
| late_night_hour | INTEGER | 熬夜提醒小时 |
| late_night_minute | INTEGER | 熬夜提醒分钟 |

## 运行

1. 安装 Flutter SDK。
2. 在 `android/local.properties` 中配置 Flutter SDK 路径，例如：

```properties
flutter.sdk=C:\\src\\flutter
```

3. 获取依赖并运行：

```bash
flutter pub get
flutter run -d android
```

项目内提供了 `android/gradlew.bat` 和 `android/gradlew`。它们会优先使用系统 Gradle；如果没有系统 Gradle，会从 Gradle 官方分发地址下载 8.14.3 到用户目录后继续构建。

## 权限说明

- 定位权限：用于当前位置天气；后台 20:00 检查天气时可能需要后台定位权限。
- 通知权限：用于喝水、生理期、天气、降温、熬夜提醒。
- 使用情况访问权限：需要在系统设置中手动开启，用于熬夜检测。
- 精确闹钟权限：用于更准时的喝水提醒。

后台任务由 Android 系统调度，`workmanager` 不是精确定时器，20:00 检查会尽量在系统允许的时间窗口内执行。

## 参考

- Open-Meteo Forecast API: https://open-meteo.com/en/docs
- flutter_local_notifications: https://pub.dev/packages/flutter_local_notifications
- workmanager: https://pub.dev/packages/workmanager
