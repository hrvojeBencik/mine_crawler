import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/di.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/constants/store_links.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/ad_service.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/flag_mode_service.dart';
import '../../../../core/services/more_games_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/rate_app_service.dart';
import '../../../../core/services/remote_config_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/whats_new_sheet.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../feedback/presentation/widgets/feedback_bottom_sheet.dart';
import '../../../subscription/presentation/bloc/subscription_bloc.dart';
import '../../../subscription/presentation/bloc/subscription_state.dart';

@RoutePage()
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _soundService = getIt<SoundService>();
  final _remoteConfig = getIt<RemoteConfigService>();
  final _analytics = getIt<AnalyticsService>();
  final _notificationService = getIt<NotificationService>();
  late bool _soundEnabled = _soundService.isSoundEnabled;
  late bool _hapticEnabled = HapticService.instance.isEnabled;
  late bool _notificationsEnabled = _notificationService.isEnabled;
  bool _showPrivacyOptions = false;

  @override
  void initState() {
    super.initState();
    _checkPrivacyOptions();
  }

  Future<void> _checkPrivacyOptions() async {
    final required = await getIt<AdService>().isPrivacyOptionsRequired();
    if (mounted && required) {
      setState(() => _showPrivacyOptions = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // PROFILE
          _buildSectionHeader('PROFILE'),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              final username = authState.user?.username ?? 'Not signed in';
              return ListTile(
                leading: const Icon(Icons.person_rounded),
                title: const Text('Username'),
                subtitle: Text(username),
                trailing: const Icon(Icons.edit_rounded, size: 18),
                onTap: authState.user != null
                    ? () => _showUsernameDialog(context, username)
                    : null,
              );
            },
          ),

          const Divider(height: 32),

          // GAMEPLAY
          _buildSectionHeader('GAMEPLAY'),
          SwitchListTile(
            title: const Text('Sound Effects'),
            subtitle: const Text('Game audio and feedback sounds'),
            secondary: const Icon(Icons.volume_up_rounded),
            value: _soundEnabled,
            onChanged: (v) {
              setState(() => _soundEnabled = v);
              _soundService.setSoundEnabled(v);
              _analytics.logSettingChanged(
                setting: 'sound_effects',
                value: v.toString(),
              );
            },
          ),
          SwitchListTile(
            title: const Text('Haptic Feedback'),
            subtitle: const Text('Vibration on interactions'),
            secondary: const Icon(Icons.vibration_rounded),
            value: _hapticEnabled,
            onChanged: (v) {
              setState(() => _hapticEnabled = v);
              HapticService.instance.setEnabled(v);
              _analytics.logSettingChanged(
                setting: 'haptic_feedback',
                value: v.toString(),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.flag_rounded),
            title: const Text('Hold to Flag Speed'),
            subtitle: Text(FlagModeService.instance.longPressLabel),
            trailing: const Icon(Icons.chevron_right_rounded, size: 18),
            onTap: _pickHoldToFlagSpeed,
          ),

          const Divider(height: 32),

          // NOTIFICATIONS
          _buildSectionHeader('NOTIFICATIONS'),
          SwitchListTile(
            title: const Text('Daily Challenge Reminder'),
            subtitle: const Text('Get reminded to play your daily challenge'),
            secondary: Icon(
              _notificationsEnabled
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_rounded,
              color: _notificationsEnabled
                  ? AppColors.warning
                  : null,
            ),
            value: _notificationsEnabled,
            onChanged: (v) => _toggleNotifications(v),
          ),
          ListTile(
            leading: const Icon(Icons.access_time_rounded),
            title: const Text('Reminder Time'),
            subtitle: Text(
              _formatReminderTime(
                _notificationService.reminderHour,
                _notificationService.reminderMinute,
              ),
            ),
            trailing: const Icon(Icons.chevron_right_rounded, size: 18),
            enabled: _notificationsEnabled,
            onTap: _notificationsEnabled ? _pickReminderTime : null,
          ),

          const Divider(height: 32),

          _buildSectionHeader('CUSTOMIZATION'),
          ListTile(
            leading: const Icon(Icons.palette_rounded),
            title: const Text('Cell Skins'),
            subtitle: const Text('Customize your board appearance'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.router.push(const SkinsRoute()),
          ),

          const Divider(height: 32),

          // SUPPORT THE GAME
          _buildSectionHeader('SUPPORT THE GAME'),
          BlocBuilder<SubscriptionBloc, SubscriptionState>(
            builder: (context, subState) {
              final isPremium = subState.maybeWhen(
                loaded: (status, _) => status.isPremium,
                orElse: () => false,
              );
              return ListTile(
                leading: Icon(
                  Icons.workspace_premium_rounded,
                  color: isPremium ? AppColors.primary : const Color(0xFFFFD700),
                ),
                title: Text(isPremium ? 'Mine Crawler Pro' : 'Go Pro — Remove Ads'),
                subtitle: Text(
                  isPremium
                      ? 'Active — Ad-free, 4th slot & free continue'
                      : 'Ad-free, 4th inventory slot & 1 free continue per run',
                ),
                trailing: isPremium
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'PRO',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => context.router.push(const PaywallRoute()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.star_rate_rounded),
            title: const Text('Rate Mine Crawler'),
            subtitle: const Text('A rating helps other players find the game'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () {
              _analytics.logRateOpened();
              RateAppService.instance.openStoreListing();
            },
          ),
          ListTile(
            leading: const Icon(Icons.ios_share_rounded),
            title: const Text('Share with a friend'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              _analytics.logAppShared();
              Share.share(
                StoreLinks.withLink(StoreLinks.appShareText),
                subject: 'Mine Crawler',
              );
            },
          ),

          // MORE GAMES (hidden until the website lists another game)
          ListenableBuilder(
            listenable: MoreGamesService.instance,
            builder: (context, _) {
              final games = MoreGamesService.instance.games;
              if (games.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 32),
                  _buildSectionHeader('MORE GAMES'),
                  for (final game in games)
                    ListTile(
                      leading: _PromoIcon(url: game.icon),
                      title: Text(game.name),
                      subtitle:
                          game.tagline.isEmpty ? null : Text(game.tagline),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () {
                        _analytics.logPromoTapped(gameId: game.id);
                        _openUrl(game.url);
                      },
                    ),
                ],
              );
            },
          ),

          const Divider(height: 32),

          // ABOUT
          _buildSectionHeader('ABOUT'),
          ListTile(
            leading: const Icon(
              Icons.new_releases_rounded,
              color: AppColors.primary,
            ),
            title: const Text("What's New"),
            subtitle: const Text('See the latest features and improvements'),
            trailing: const Icon(Icons.chevron_right_rounded, size: 18),
            onTap: () => WhatsNewSheet.show(context),
          ),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final version = snapshot.data?.version ?? '...';
              final build = snapshot.data?.buildNumber ?? '';
              return ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('Version'),
                subtitle: Text('$version ($build)'),
              );
            },
          ),
          if (_showPrivacyOptions)
            ListTile(
              leading: const Icon(Icons.tune_rounded),
              title: const Text('Privacy & Ad Settings'),
              subtitle: const Text('Manage ad consent preferences'),
              trailing: const Icon(Icons.chevron_right_rounded, size: 18),
              onTap: () => getIt<AdService>().showPrivacyOptionsForm(),
            ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => _openUrl(_remoteConfig.privacyPolicyUrl),
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => _openUrl(_remoteConfig.termsOfServiceUrl),
          ),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('Send Feedback'),
            subtitle: const Text('Report a bug or suggest a feature'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => FeedbackBottomSheet.show(context),
          ),

          // DEV OPTIONS (debug only)
          if (kDebugMode) ...[
            const Divider(height: 32),
            _buildSectionHeader('DEVELOPER'),
            ListTile(
              leading: const Icon(Icons.developer_mode_rounded),
              title: const Text('Developer Options'),
              subtitle: const Text('Unlock content, inject data, reset state'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.router.push(const DevOptionsRoute()),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title,
        style: context.textTheme.labelMedium?.copyWith(
          letterSpacing: 1.5,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _toggleNotifications(bool v) async {
    if (v) {
      final granted = await _notificationService.requestPermission();
      if (!granted) {
        _analytics.logNotificationPermissionDenied();
        if (!mounted) return;
        context.showSnack(
          'Notification permission denied. '
          'Enable it in your device settings.',
        );
        return;
      }
      _analytics.logNotificationPermissionGranted();
    }
    await _notificationService.setEnabled(v);
    if (!mounted) return;
    setState(() => _notificationsEnabled = v);
    if (v) {
      _analytics.logNotificationEnabled();
    } else {
      _analytics.logNotificationDisabled();
    }
    _analytics.logSettingChanged(
      setting: 'daily_reminder',
      value: v.toString(),
    );
  }

  String _formatReminderTime(int hour, int minute) {
    final time = TimeOfDay(hour: hour, minute: minute);
    final h = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final m = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Future<void> _pickHoldToFlagSpeed() async {
    final current = FlagModeService.instance.longPressMs;
    final options = [
      (FlagModeService.fastHoldMs, 'Fast (200ms)', 'Snappy flagging for quick players'),
      (FlagModeService.normalHoldMs, 'Normal (260ms)', 'Balanced — recommended default'),
      (FlagModeService.slowHoldMs, 'Slow (420ms)', 'Extra safety against accidental flags'),
    ];
    final picked = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  'Hold to Flag Speed',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 8),
              for (final (ms, title, subtitle) in options)
                ListTile(
                  leading: Icon(
                    current == ms
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: current == ms ? AppColors.primary : null,
                  ),
                  title: Text(title),
                  subtitle: Text(subtitle),
                  onTap: () => Navigator.of(ctx).pop(ms),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      await FlagModeService.instance.setLongPressMs(picked);
      _analytics.logSettingChanged(
        setting: 'hold_to_flag_ms',
        value: picked.toString(),
      );
      setState(() {});
    }
  }

  Future<void> _pickReminderTime() async {
    final current = TimeOfDay(
      hour: _notificationService.reminderHour,
      minute: _notificationService.reminderMinute,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
              surface: AppColors.surface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      await _notificationService.setReminderTime(picked.hour, picked.minute);
      _analytics.logNotificationTimeChanged(
        hour: picked.hour,
        minute: picked.minute,
      );
      _analytics.logSettingChanged(
        setting: 'reminder_time',
        value: '${picked.hour}:${picked.minute}',
      );
      setState(() {});
    }
  }

  void _showUsernameDialog(BuildContext context, String currentUsername) {
    final controller = TextEditingController(text: currentUsername);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Username'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: 'Enter new username',
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != currentUsername) {
                context
                    .read<AuthBloc>()
                    .add(UpdateUsername(username: newName));
                context.showSnack('Username updated');
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

/// A promoted game's icon, with a plain fallback while it loads or fails.
class _PromoIcon extends StatelessWidget {
  const _PromoIcon({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    const fallback = Icon(Icons.videogame_asset_rounded);
    if (url.isEmpty) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : fallback,
      ),
    );
  }
}
