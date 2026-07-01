import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/helpers/routing_extensions.dart';
import 'package:rider_app/core/localization/localization_ext.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/auth/auth_cubit.dart';
import 'package:rider_app/cubit/main/text_scale_cubit.dart';
import 'package:rider_app/features/settings/privacy_policy_screen.dart';
import 'package:rider_app/features/settings/terms_screen.dart';
import 'package:rider_app/features/widgets/lang_switcher.dart';
import 'package:rider_app/features/widgets/theme_switcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: cs.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l.settings, style: AppTextStyles.pageTitle(context)),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 8),

    // ─── Preferences ─────────────────────────────────────
          _SectionHeader(label: context.l.preferences),
          _ListGroup(
            children: [
              // User info tile
              _SettingsTile(
                icon: Icons.person_outline_rounded,
              label: context.l.profile,
subtitle: context.l.profile_subtitle,
                onTap: () {
                 context.pop();
                },
              ),
              _SettingsTile(
                icon: Icons.language_rounded,
               label: context.l.language,

                trailing: const LangSwitcher(),
              ),
              _SettingsTile(
                icon: Icons.contrast_rounded,
label: context.l.appearance,
                trailing: const ThemeSwitcher(),
              ),
              _SettingsTile(
                icon: Icons.notifications_none_rounded,
label: context.l.notifications,
                trailing: _NotificationToggle(),
              ),
              _SettingsTile(
                icon: Icons.text_fields_rounded,
label: context.l.font_size,                onTap: () {
  _showTextSizeDialog(context);
},
                isLast: true,
              ),
            ],
          ),



          const SizedBox(height: 24),
          // ─── Account ─────────────────────────────────────────
          _SectionHeader(label: context.l.account),
          _ListGroup(
            children: [
              _SettingsTile(
                icon: Icons.lock_outline_rounded,
label: context.l.reset_password,
                onTap: () {
                  // TODO: navigate to reset password
                },
              ),
              _SettingsTile(
                icon: Icons.email_outlined,
label: context.l.change_email,
                onTap: () {
                  // TODO: navigate to change email
                },
              ),
              _SettingsTile(
                icon: Icons.logout_rounded,
label: context.l.sign_out,
                labelColor: AppColors.warning,
                iconColor: AppColors.warning,
                onTap: () => _showConfirmDialog(
                  context,
                  title: context.l.sign_out_title,

                 message: context.l.sign_out_message,

                  confirmLabel: context.l.sign_out,
                  confirmColor: AppColors.warning,
                  onConfirm: () {
                    // TODO: dispatch sign out
                    context.read<AuthCubit>().logout();
                  },
                ),
                isLast: true,
              ),
            ],
          ),

          // Danger zone — standalone
          const SizedBox(height: 4),
          _ListGroup(
            children: [
              _SettingsTile(
                icon: Icons.delete_outline_rounded,
                label: context.l.delete_account,
                labelColor: AppColors.danger,
                iconColor: AppColors.danger,
                onTap: () => _showConfirmDialog(
                  context,
                  title: context.l.delete_account,
                  message: context.l.delete_account_message,

                  confirmLabel: context.l.delete_account,
                  confirmColor: AppColors.danger,
                  onConfirm: () {
                    // TODO: dispatch delete account
                  },
                ),
                isLast: true,
              ),
            ],
          ),

      
          const SizedBox(height: 24),

          // ─── Legal ───────────────────────────────────────────
          _SectionHeader(label: context.l.legal),
          _ListGroup(
            children: [
              _SettingsTile(
                icon: Icons.shield_outlined,
                label: 'Privacy Policy',
                onTap: () {
                   Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const PrivacyPolicyScreen(),
    ),
  );
                },
              ),
              _SettingsTile(
                icon: Icons.description_outlined,
                label: 'Terms of Service',
                onTap: () {
                    Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const TermsScreen(),
    ),
  );
                },
                isLast: true,
              ),
            ],
          ),

          const SizedBox(height: 48),
        ],
      ),
    );
  }
void _showTextSizeDialog(BuildContext context) {
  final cubit = context.read<TextScaleCubit>();

  double temp = cubit.state;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),

                Text(
                  "Text Size",
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 6),

                Text(
                  "Adjust how text appears across the app",
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 24),

                // Live preview card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Preview Title",
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium!
                            .copyWith(fontSize: 18 * temp),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "This is how your text will look in the app.",
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium!
                            .copyWith(fontSize: 14 * temp),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Slider
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 10,
                    ),
                  ),
                  child: Slider(
                    min: 0.8,
                    max: 1.4,
                    divisions: 6,
                    value: temp,
                    label: "${(temp * 100).round()}%",
                    onChanged: (v) {
                      setState(() => temp = v);
                    },
                  ),
                ),

                const SizedBox(height: 10),

                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("A",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        )),
                    Text("A",
                        style: TextStyle(
                          fontSize: 20,
                          color: Colors.grey,
                        )),
                  ],
                ),

                const SizedBox(height: 24),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.l.cancel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          cubit.setScale(temp);
                          Navigator.pop(context);
                        },
                        child: const Text("Apply"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}
  void _showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard / 2),
        ),
        title: Text(title, style: AppTextStyles.sectionTitle(context)),
        content: Text(message, style: AppTextStyles.muted(context)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
            child: Text(
              confirmLabel,
              style: TextStyle(
                  color: confirmColor, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
          left: AppDimens.paddingH, bottom: 8, top: 4),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.caption(context).copyWith(
          letterSpacing: 1.2,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── List Group (surface bg, clips children) ──────────────────────────────────

class _ListGroup extends StatelessWidget {
  const _ListGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppDimens.paddingH),
      decoration: BoxDecoration(
        color: isDark ? const Color.fromARGB(255, 27, 33, 38) : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}

// ─── Settings Tile ────────────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.labelColor,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? labelColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final resolvedIcon = iconColor ?? AppColors.dustyBlue;
    final resolvedLabel = labelColor ?? cs.onSurface;
    final dividerColor = AppColors.divider(context);

      final isDark = Theme.of(context).brightness == Brightness.dark;


    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: isLast
              ? const BorderRadius.vertical(
                  bottom: Radius.circular(AppDimens.radiusInput))
              : BorderRadius.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingH, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: resolvedIcon, size: 20),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.bodyBold(context)
                            .copyWith(color: resolvedLabel),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!,
                            style: AppTextStyles.muted(context)
                                .copyWith(fontSize: 12)),
                      ],
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurface.withValues(alpha: 0.25),
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            indent: AppDimens.paddingH + 34, // aligns with text, skips icon
            endIndent: 0,
            color: dividerColor,
          ),
      ],
    );
  }
}

// ─── Notification Toggle ──────────────────────────────────────────────────────

class _NotificationToggle extends StatefulWidget {
  @override
  State<_NotificationToggle> createState() => _NotificationToggleState();
}

class _NotificationToggleState extends State<_NotificationToggle> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: _enabled,
      activeColor: AppColors.dustyBlue,
      onChanged: (v) {
        setState(() => _enabled = v);
        // TODO: persist notification preference
      },
    );
  }
}