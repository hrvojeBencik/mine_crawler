import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/di.dart';
import '../../../../app/router.gr.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/services/flag_mode_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

@RoutePage()
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _soundService = getIt<SoundService>();
  late bool _soundEnabled = _soundService.isSoundEnabled;
  late bool _hapticEnabled = HapticService.instance.isEnabled;
  late bool _tapToChooseFlag =
      FlagModeService.instance.mode == FlagMode.tapToChoose;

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
            },
          ),

          const Divider(height: 32),

          // FLAG MODE
          _buildSectionHeader('FLAG MODE'),
          SwitchListTile(
            title: Text(
              _tapToChooseFlag ? 'Tap to choose action' : 'Long-press to flag',
            ),
            subtitle: Text(
              _tapToChooseFlag
                  ? 'Tap a cell to pick between revealing it or placing a flag'
                  : 'Tap to reveal a cell, hold to place a flag',
            ),
            secondary: Icon(
              _tapToChooseFlag
                  ? Icons.touch_app_rounded
                  : Icons.back_hand_rounded,
            ),
            value: _tapToChooseFlag,
            onChanged: (v) {
              setState(() => _tapToChooseFlag = v);
              FlagModeService.instance.setMode(
                v ? FlagMode.tapToChoose : FlagMode.longPress,
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.palette_rounded),
            title: const Text('Cell Skins'),
            subtitle: const Text('Customize your board appearance'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.router.push(const SkinsRoute()),
          ),

          const Divider(height: 32),

          // ABOUT
          _buildSectionHeader('ABOUT'),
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
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => _openUrl('https://example.com/privacy'),
            // TODO: Replace with actual privacy policy URL
          ),
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => _openUrl('https://example.com/terms'),
            // TODO: Replace with actual terms URL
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
