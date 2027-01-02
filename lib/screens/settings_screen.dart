import 'package:material_ui/material_ui.dart';

import '../widgets/glass_app_bar.dart';

import '../data/cities_data.dart';
import '../models/models.dart';
import '../services/adhan_notifications.dart';
import '../services/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.appState});

  final AppState appState;

  void _showCitySheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: kPresetCities.length,
          itemBuilder: (context, index) {
            final city = kPresetCities[index];
            final selected = city.id == appState.selectedCity.id;
            return ListTile(
              title: Text(city.displayName),
              subtitle: Text(city.defaultMethod.label),
              trailing: selected ? const Icon(Icons.check_rounded) : null,
              onTap: () {
                appState.setCity(city);
                Navigator.pop(context);
              },
            );
          },
        ),
      ),
    );
  }

  void _showMethodSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: PrayerCalcMethod.values.map((m) {
            final selected = m == appState.calcMethod;
            return ListTile(
              title: Text(m.label),
              trailing: selected ? const Icon(Icons.check_rounded) : null,
              onTap: () {
                appState.setCalcMethod(m);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة تعيين التقدم'),
        content: const Text(
          'هل تريد تصفير عدادات الأذكار اليومية وإجمالي التسبيحات؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.resetAllProgress();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تصفير التقدم بنجاح')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text('الإعدادات'),
            backgroundColor: Colors.transparent,
            scrolledUnderElevation: 0,
            flexibleSpace: const GlassBackground(),
          ),
          body: Builder(
            builder: (context) => ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 8,
              16,
              32,
            ),
            children: [
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: const Text('إشعارات الأذان'),
                  subtitle: const Text('تنبيه عند دخول وقت كل صلاة'),
                  value: appState.adhanEnabled,
                  onChanged: (value) async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (value && !await AdhanNotifications.requestPermissions()) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('فعّل إذن الإشعارات من إعدادات الهاتف'),
                        ),
                      );
                      return;
                    }
                    await appState.setAdhanEnabled(value);
                  },
                ),
              ),
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.volume_up_rounded),
                  title: const Text('صوت الأذان'),
                  subtitle: const Text('لو مقفول يوصلك الإشعار صامت'),
                  value: appState.adhanSound,
                  onChanged: appState.adhanEnabled
                      ? appState.setAdhanSound
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
                child: Text(
                  'المظهر وتصميم Material You',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.palette_rounded),
                      title: const Text('الألوان الديناميكية (Material You)'),
                      subtitle: const Text(
                        'تتغير ألوان التطبيق تلقائيًا حسب خلفية الهاتف (Android 12+)',
                      ),
                      value: appState.useDynamicColor,
                      onChanged: appState.setUseDynamicColor,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.contrast_rounded),
                      title: const Text('وضع AMOLED الأسود الحقيقي'),
                      subtitle: const Text(
                        'خلفية سوداء نقية (#000000) في الوضع الداكن مع ألوان Material You',
                      ),
                      value: appState.useAmoled,
                      onChanged: appState.setUseAmoled,
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'وضع العرض',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('تلقائي'),
                                icon: Icon(Icons.brightness_auto_rounded),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('فاتح'),
                                icon: Icon(Icons.light_mode_rounded),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('داكن'),
                                icon: Icon(Icons.dark_mode_rounded),
                              ),
                            ],
                            selected: {appState.themeMode},
                            onSelectionChanged: (set) =>
                                appState.setThemeMode(set.first),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Row(
                        children: [
                          const Icon(Icons.text_fields_rounded),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'حجم خط القرآن (${appState.quranFontSize.round()})',
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Slider(
                      value: appState.quranFontSize,
                      min: 18,
                      max: 40,
                      divisions: 22,
                      onChanged: appState.setQuranFontSize,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
                child: Text(
                  'مواقيت الصلاة',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.location_on_rounded),
                      title: const Text('المدينة الحالية'),
                      subtitle: Text(appState.selectedCity.displayName),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showCitySheet(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.calculate_rounded),
                      title: const Text('طريقة حساب المواقيت'),
                      subtitle: Text(appState.calcMethod.label),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showMethodSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
                child: Text(
                  'البيانات',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: const Text('إعادة تعيين الأذكار والتسبيحات'),
                  subtitle: const Text('تصفير عداد اليوم وإجمالي المسبحة'),
                  onTap: () => _confirmReset(context),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'مأثور (MATHOOR) • الإصدار 1.1.0\nمبني بتصميم Material You 3\nتطوير: سيف الدين إسماعيل',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          ),
        );
      },
    );
  }
}
