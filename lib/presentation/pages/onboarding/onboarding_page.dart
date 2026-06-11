import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../domain/entities/user_profile.dart';
import '../../providers/app_providers.dart';
import '../../viewmodels/home_view_model.dart';
import '../../viewmodels/onboarding_view_model.dart';
import '../../widgets/warm_card.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  Gender _gender = Gender.female;
  final _ageController = TextEditingController(text: '24');
  final _heightController = TextEditingController(text: '165');
  final _weightController = TextEditingController(text: '50');
  final _cycleController = TextEditingController(text: '28');
  final _periodLengthController = TextEditingController(text: '5');
  DateTime _lastPeriodStart = DateTime.now().subtract(const Duration(days: 12));

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _cycleController.dispose();
    _periodLengthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(onboardingViewModelProvider, (previous, next) {
      if (previous?.isLoading == true && next.hasValue) {
        ref.invalidate(onboardingRequiredProvider);
        ref.invalidate(homeViewModelProvider);
      }
    });

    final state = ref.watch(onboardingViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('GY的小助手')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '先把基础信息填好，我会在本地帮你记住。',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              WarmCard(
                child: Column(
                  children: <Widget>[
                    SegmentedButton<Gender>(
                      segments: const <ButtonSegment<Gender>>[
                        ButtonSegment(
                          value: Gender.female,
                          icon: Icon(Icons.female),
                          label: Text('女'),
                        ),
                        ButtonSegment(
                          value: Gender.male,
                          icon: Icon(Icons.male),
                          label: Text('男'),
                        ),
                        ButtonSegment(
                          value: Gender.other,
                          icon: Icon(Icons.favorite_border),
                          label: Text('其他'),
                        ),
                      ],
                      selected: <Gender>{_gender},
                      onSelectionChanged: (value) {
                        setState(() => _gender = value.first);
                      },
                    ),
                    const SizedBox(height: 12),
                    _numberField(_ageController, '年龄', '岁'),
                    _numberField(_heightController, '身高', 'cm'),
                    _numberField(_weightController, '体重', 'kg'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              WarmCard(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('最近一次月经开始日期'),
                      subtitle: Text(AppDateUtils.shortDate(_lastPeriodStart)),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: _pickDate,
                    ),
                    _numberField(_cycleController, '平均周期', '天'),
                    _numberField(_periodLengthController, '经期持续', '天'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: state.isLoading ? null : _submit,
                icon: state.isLoading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: const Text('保存并开始'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              if (state.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    '保存失败：${state.error}',
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String label,
    String suffix,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final number = double.tryParse(value ?? '');
          if (number == null || number <= 0) {
            return '请输入有效数字';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastPeriodStart,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      locale: const Locale('zh', 'CN'),
    );
    if (picked != null) {
      setState(() => _lastPeriodStart = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    await ref.read(onboardingViewModelProvider.notifier).save(
          gender: _gender,
          age: int.parse(_ageController.text),
          heightCm: double.parse(_heightController.text),
          weightKg: double.parse(_weightController.text),
          lastPeriodStart: _lastPeriodStart,
          averageCycleDays: int.parse(_cycleController.text),
          periodLengthDays: int.parse(_periodLengthController.text),
        );
  }
}
