import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/cubit/profile/profile_cubit.dart';
import 'package:rider_app/cubit/profile/profile_state.dart';
import 'package:rider_app/features/Screens/settings_screen.dart';

class ProfileTab extends StatelessWidget {
  final ScrollController scrollController;
  const ProfileTab({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: Text("Profile", style: AppTextStyles.pageTitle(context)),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingH),
            children: [
              const SizedBox(height: 20),
              _buildAvatar(context, state),
              const SizedBox(height: 32),

              _buildSectionHeader(context, "Account Information"),
              _buildActionTile(
                context,
                icon: Icons.person_outline,
                label: "Full Name",
                value: state.user.name,
                onTap: () => _showEditSheet(context, "Name", state.user.name),
              ),
              _buildActionTile(
                context,
                icon: Icons.email_outlined,
                label: "Email Address",
                value: state.user.email,
                onTap: () => _showEditSheet(context, "Email", state.user.email),
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  // ─── UI Components ────────────────────────────────────────────────────────

  Widget _buildAvatar(BuildContext context, ProfileState state) {
    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: AppColors.mutedBlue.withValues(alpha: 0.1),
            backgroundImage: state.profilePicture != null
                ? NetworkImage(state.profilePicture)
                : null,
            child: state.profilePicture == null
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
                child:
                    const Icon(Icons.camera_alt, color: Colors.white, size: 20),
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
          Text("Edit $fieldName",
              style: AppTextStyles.sectionTitle(context)),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.lightBackground.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AppDimens.radiusInput),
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
                Navigator.pop(context);

                final cubit = context.read<ProfileCubit>();
                if (fieldName == 'Name') {
                  await cubit.updateName(value);
                  debugPrint("Name updated to: $value");
                } else if (fieldName == 'Email') {
                  await cubit.updateEmail(value);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dustyBlue,
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimens.radiusButton)),
              ),
              child: Text(
                "Save Changes",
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
                color: Colors.grey,
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined,
                color: AppColors.dustyBlue),
            title: const Text("Take a Photo"),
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
            title: const Text("Choose from Gallery"),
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