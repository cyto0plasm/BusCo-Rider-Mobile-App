import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/feedback/flash_cubit.dart';
import 'package:rider_app/cubit/main/bottom_bar_visibility_cubit.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/features/homeSections/favourite_bus_teaser.dart';
import 'package:rider_app/features/settings/settings_screen.dart';
import 'package:rider_app/l10n/app_localizations.dart';
import 'package:rider_app/features/widgets/masked_balance.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final ScrollController _controller = ScrollController();

  @override
void initState() {
  super.initState();

  _controller.addListener(() {
    final cubit = context.read<BottomBarVisibilityCubit>();
    final direction = _controller.position.userScrollDirection.name;
    if (direction == "reverse") {
      cubit.hide();
    } else if (direction == "forward") {
      cubit.show();
    }
  });
bool loaded = false;
  WidgetsBinding.instance.addPostFrameCallback((_) {
  if (!mounted || loaded) return;

  loaded = true;

  context.read<ProfileCubit>().loadProfile();
  context.read<ProfileCubit>().loadCard();
});
}
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        title: Text(l10n.profileTitle, style: AppTextStyles.pageTitle(context)),
        centerTitle: true,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),

      body: BlocListener<ProfileCubit, ProfileState>(
  listenWhen: (previous, current) {
    return previous.successMessage != current.successMessage ||
        previous.errorMessage != current.errorMessage;
  },
  listener: (context, state) {
    if (state.successMessage != null &&
        state.successMessage!.isNotEmpty) {
      context.read<FlashCubit>().success(
            state.successMessage!,
          );

      // consume message safely
      Future.microtask(() {
        if (context.mounted) {
          context.read<ProfileCubit>().clearMessages();
        }
      });
    }

    if (state.errorMessage != null &&
        state.errorMessage!.isNotEmpty) {
      context.read<FlashCubit>().error(
            state.errorMessage!,
          );

      // consume message safely
      Future.microtask(() {
        if (context.mounted) {
          context.read<ProfileCubit>().clearMessages();
        }
      });
    }
  },

  child: BlocBuilder<ProfileCubit, ProfileState>(
    builder: (context, state) {
      if (state.isProfileLoading) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      return RefreshIndicator(
        onRefresh: () async {
          await context.read<ProfileCubit>().loadProfile();
          await context.read<ProfileCubit>().loadCard();
        },

        child: ListView(
          controller: _controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingH,
          ).copyWith(bottom: 100),

          children: [
            const SizedBox(height: 20),
            _buildAvatar(context, state),
            const SizedBox(height: 32),

            _buildSectionHeader(
              context,
              l10n.profileAccountInfo,
            ),

            _buildActionTile(
              context,
              icon: Icons.person_outline,
              label: l10n.profileFullName,
              value: state.user.name,
              onTap: () => _showEditSheet(
                context,
                l10n.profileTitle,
                state.user.name,
              ),
            ),

            _buildActionTile(
              context,
              icon: Icons.email_outlined,
              label: l10n.profileEmail,
              value: state.user.email,
              onTap: () => _showEditSheet(
                context,
                l10n.profileEmail,
                state.user.email,
              ),
            ),

            _buildActionTile(
              context,
              icon: Icons.phone_outlined,
              label: l10n.profilePhone,
              value: state.user.phone,
              onTap: () => _showEditSheet(
                context,
                l10n.profilePhone,
                state.user.phone,
              ),
            ),

            const SizedBox(height: 32),

            _buildSectionHeader(
              context,
              l10n.profileTransitCard,
            ),

            _buildCardSection(context, state),

            if (state.user.hasWallet) ...[
              const SizedBox(height: 32),

              _buildSectionHeader(
                context,
                l10n.profileWallet,
              ),

              _buildWalletTile(context, state),
            ],
                        const SizedBox(height: 32),

            const FavouriteBusTeaser(),                           // ← add to here


            const SizedBox(height: 32),
          ],
        ),
      );
    },
  ),
),   );
  
}

  // ─── Card Section ─────────────────────────────────────────────────────────
Widget _buildWalletTile(BuildContext context, ProfileState state) {
  final l10n = AppLocalizations.of(context)!;
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.mutedBlue.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      border: Border.all(
        color: AppColors.mutedBlue.withValues(alpha: 0.15),
      ),
    ),
    child: Row(
      children: [
        const Icon(Icons.account_balance_wallet_outlined,
            color: AppColors.mutedBlue),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.profileWallet, style: AppTextStyles.label(context)),
            const SizedBox(height: 2),
           MaskedBalance(
              profileId: state.user.profileId,
              formattedBalance: state.user.formattedBalance,
              textStyle: AppTextStyles.heading(context)
                  .copyWith(color: AppColors.mutedBlue),
            ),
          ],
        ),
      ],
    ),
  );
}
  Widget _buildCardSection(BuildContext context, ProfileState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.isCardLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.card == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.mutedBlue.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          border: Border.all(
            color: AppColors.mutedBlue.withValues(alpha: 0.15),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.credit_card_off_outlined,
                color: AppColors.mutedBlue.withValues(alpha: 0.5)),
            const SizedBox(width: 12),
            Text(
              l10n.profileNoCard,
              style: AppTextStyles.muted(context),
            ),
          ],
        ),
      );
    }

    final card = state.card!;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.mutedBlue,
        borderRadius: BorderRadius.circular(AppDimens.radiusInput),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.profileTransitCard,
                style: AppTextStyles.label(context)
                    .copyWith(color: Colors.white70),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: card.blocked
                      ? Colors.red.withValues(alpha: 0.2)
                      : Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  card.blocked ? l10n.profileBlocked : l10n.profileActive,
                  style: TextStyle(
                    color: card.blocked ? Colors.redAccent : Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            card.uid.toUpperCase().replaceAllMapped(
                  RegExp(r'.{4}'),
                  (m) => '${m.group(0)} ',
                ),
            style: AppTextStyles.heading(context).copyWith(
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.profileIssued(_formatDate(card.createdAt)),
            style: AppTextStyles.muted(context)
                .copyWith(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      "${date.day}/${date.month}/${date.year}";

  // ─── UI Components ────────────────────────────────────────────────────────
Widget _buildAvatar(BuildContext context, ProfileState state) {
  final path = state.user.avatarUrl;
  final localPath = state.localImagePath;

  ImageProvider? imageProvider;

  if (localPath != null && localPath.isNotEmpty) {
    imageProvider = FileImage(File(localPath));
  } else if (path != null && path.isNotEmpty) {
    final bustedUrl = '$path?t=${DateTime.now().millisecondsSinceEpoch}';
    imageProvider = NetworkImage(bustedUrl);
  }

  return Center(
    child: Stack(
      children: [
        CircleAvatar(
          key: ValueKey(localPath ?? path),
          radius: 60,
          backgroundColor: AppColors.mutedBlue.withValues(alpha: 0.1),
          backgroundImage: imageProvider,
          child: imageProvider == null
              ? Text(
                  state.user.initials,
                  style: AppTextStyles.heading(context)
                      .copyWith(color: AppColors.mutedBlue),
                )
              : null,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: GestureDetector(
            onTap: () => _showImageSourceSheet(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.mutedBlue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
            ),
          ),
        ),
      ],
    ),
  );
}
 
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: AppTextStyles.sectionTitle(context)
            .copyWith(color: AppColors.mutedBlue),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.dustyBlue),
      title: Text(label, style: AppTextStyles.label(context)),
      subtitle: Text(value, style: AppTextStyles.bodyBold(context)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput)),
    );
  }
}

// ─── Bottom Sheets ────────────────────────────────────────────────────────────

void _showEditSheet(
    BuildContext context, String fieldName, String currentValue) {
  final controller = TextEditingController(text: currentValue);
  final l10n = AppLocalizations.of(context)!;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppDimens.radiusCard)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Edit $fieldName", style: AppTextStyles.sectionTitle(context)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            autofocus: true,
            keyboardType: fieldName == l10n.profilePhone
                ? TextInputType.phone
                : fieldName == l10n.profileEmail
                    ? TextInputType.emailAddress
                    : TextInputType.text,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.lightBackground.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusInput),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: AppDimens.buttonHeight,
            child: ElevatedButton(
              onPressed: () async {
                final value = controller.text.trim();
                if (value.isEmpty) return;
                final cubit = context.read<ProfileCubit>();
                Navigator.pop(context);
                if (fieldName == l10n.profileTitle) {
                  await cubit.updateName(value);
                } else if (fieldName == l10n.profileEmail) {
                  await cubit.updateEmail(value);
                } else if (fieldName == l10n.profilePhone) {
                  await cubit.updatePhone(value);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dustyBlue,
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimens.radiusButton)),
              ),
              child: Text(
                l10n.profileSaveChanges,
                style: AppTextStyles.buttonText(context)
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}


void _showImageSourceSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius:
          BorderRadius.vertical(top: Radius.circular(AppDimens.radiusCard)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            height: 4,
            width: 40,
            decoration: BoxDecoration(
                color: Colors.grey, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined,
                color: AppColors.dustyBlue),
            title:  Text(l10n.profileTakePhoto),
            onTap: () {
              Navigator.pop(context);
              context
                  .read<ProfileCubit>()
                  .updateProfileImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined,
                color: AppColors.dustyBlue),
            title: Text(l10n.profileChooseGallery),
            onTap: () {
              Navigator.pop(context);
              context
                  .read<ProfileCubit>()
                  .updateProfileImage(ImageSource.gallery);
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );
}