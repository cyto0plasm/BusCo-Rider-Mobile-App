import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rider_app/views/widgets/shared_widgets.dart';
import '../../controllers/trip_controller.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/wallet_controller.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/bus_controller.dart';
import '../../models/trip_model.dart';
import '../../models/notification_model.dart';
import '../../models/bus_model.dart';
import '../../core/app_constants.dart';

// ─── Trip History View ────────────────────────────────────────────────────────
class TripHistoryView extends StatelessWidget {
  const TripHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final tripCtrl = context.watch<TripController>();
    final grouped  = tripCtrl.grouped;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Trip History'),
        leading: BackButton(color: AppColors.navyBlue),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          children: [
            const SizedBox(height: 8),
            AppCard(
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _SummaryItem(label: 'Total Trips', value: '${tripCtrl.allTrips.length}'),
                Container(width: 1, height: 40, color: AppColors.navyBlue.withOpacity(0.1)),
                _SummaryItem(label: 'Today', value: '${tripCtrl.todayCount}'),
                Container(width: 1, height: 40, color: AppColors.navyBlue.withOpacity(0.1)),
                _SummaryItem(
                  label: 'Total Spent',
                  value: 'EGP ${tripCtrl.allTrips.fold(0.0, (s, t) => s + t.price).toStringAsFixed(0)}',
                ),
              ]),
            ),
            const SizedBox(height: 8),
            ...grouped.entries.map((e) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    e.key,
                    style: TextStyle(
                      color: AppColors.navyBlue.withOpacity(0.5),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ...e.value.map((t) => _DetailedTripTile(trip: t)),
              ],
            )),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(value, style: const TextStyle(color: AppColors.navyBlue, fontSize: 20, fontWeight: FontWeight.w700)),
      Text(label, style: AppTextStyles.muted),
    ]);
  }
}

class _DetailedTripTile extends StatelessWidget {
  final Trip trip;
  const _DetailedTripTile({required this.trip});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            const Icon(Icons.directions_bus, color: AppColors.skyBlue, size: 18),
            const SizedBox(width: 6),
            Text(trip.bus, style: const TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w700, fontSize: 15)),
          ]),
          Text('- EGP ${trip.price.toStringAsFixed(2)}',
              style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700, fontSize: 15)),
        ]),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(10)),
          child: Column(children: [
            _Detail(label: 'Line',   value: trip.line),
            _Detail(label: 'Driver', value: trip.driver),
            _Detail(label: 'From',   value: trip.from),
            _Detail(label: 'To',     value: trip.to),
            _Detail(label: 'Time',   value: trip.time, isLast: true),
          ]),
        ),
      ]),
    );
  }
}

class _Detail extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;
  const _Detail({required this.label, required this.value, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTextStyles.muted),
        Text(value, style: const TextStyle(color: AppColors.navyBlue, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ─── Profile View ─────────────────────────────────────────────────────────────
class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileController>().user;
    _nameCtrl  = TextEditingController(text: user.name);
    _emailCtrl = TextEditingController(text: user.email);
    _phoneCtrl = TextEditingController(text: user.phone);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile Photo',
                style: TextStyle(
                  color: AppColors.navyBlue,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose how to update your photo',
                style: TextStyle(color: AppColors.navyBlue.withOpacity(0.5), fontSize: 13),
              ),
              const SizedBox(height: 20),
              _ImageSourceTile(
                icon: Icons.photo_library_outlined,
                label: 'Choose from Gallery',
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
              ),
              const SizedBox(height: 10),
              _ImageSourceTile(
                icon: Icons.camera_alt_outlined,
                label: 'Take a Photo',
                onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
              ),
              if (_selectedImage != null) ...[
                const SizedBox(height: 10),
                _ImageSourceTile(
                  icon: Icons.delete_outline,
                  label: 'Remove Photo',
                  color: AppColors.danger,
                  onTap: () { Navigator.pop(context); setState(() => _selectedImage = null); },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileController>();
    final user    = profile.user;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Profile'),
        leading: BackButton(color: AppColors.navyBlue),
        actions: [
          TextButton(
            onPressed: profile.isEditing ? profile.cancelEditing : profile.toggleEditing,
            child: Text(
              profile.isEditing ? 'Cancel' : 'Edit',
              style: const TextStyle(color: AppColors.skyBlue, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // Avatar with camera overlay
            GestureDetector(
              onTap: _showImageSourceSheet,
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.skyBlue,
                    backgroundImage: _selectedImage != null ? FileImage(_selectedImage!) : null,
                    child: _selectedImage == null
                        ? Text(
                            user.initials,
                            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
                          )
                        : null,
                  ),
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.navyBlue,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.cream, width: 2.5),
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.white, size: 17),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap to change photo',
              style: TextStyle(color: AppColors.navyBlue.withOpacity(0.4), fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text(user.name, style: AppTextStyles.heading),
            Text('Rider ID: #${user.id}', style: AppTextStyles.muted),
            const SizedBox(height: 28),
            AppCard(
              child: Column(children: [
                _ProfileField(icon: Icons.person_outline,  label: 'Full Name', ctrl: _nameCtrl,  enabled: profile.isEditing),
                const Divider(color: Color(0xFFF0F0F0), height: 24),
                _ProfileField(icon: Icons.email_outlined,  label: 'Email',     ctrl: _emailCtrl, enabled: profile.isEditing),
                const Divider(color: Color(0xFFF0F0F0), height: 24),
                _ProfileField(icon: Icons.phone_outlined,  label: 'Phone',     ctrl: _phoneCtrl, enabled: profile.isEditing),
              ]),
            ),
            if (profile.isEditing) ...[
              const SizedBox(height: 8),
              AppButton(
                label: 'Save Changes',
                isLoading: profile.isSaving,
                onTap: () => profile.saveProfile(
                  name: _nameCtrl.text,
                  email: _emailCtrl.text,
                  phone: _phoneCtrl.text,
                ),
              ),
            ],
            const SizedBox(height: 20),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _MenuTile(icon: Icons.notifications_none, label: 'Notifications', onTap: () => Navigator.pushNamed(context, AppRoutes.notifs)),
                const Divider(height: 1, indent: 56),
                _MenuTile(icon: Icons.lock_outline,       label: 'Change Password', onTap: () {}),
                const Divider(height: 1, indent: 56),
                _MenuTile(icon: Icons.help_outline,       label: 'Help & Support',  onTap: () {}),
                const Divider(height: 1, indent: 56),
                _MenuTile(
                  icon: Icons.logout,
                  label: 'Sign Out',
                  onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                  danger: true,
                ),
              ]),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _ImageSourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _ImageSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.navyBlue,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 15)),
        ]),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController ctrl;
  final bool enabled;
  const _ProfileField({required this.icon, required this.label, required this.ctrl, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: AppColors.skyBlue, size: 20),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: AppColors.navyBlue.withOpacity(0.45), fontSize: 11)),
          const SizedBox(height: 2),
          enabled
              ? TextField(
                  controller: ctrl,
                  style: const TextStyle(color: AppColors.navyBlue, fontSize: 15, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.zero, border: InputBorder.none),
                )
              : Text(ctrl.text, style: const TextStyle(color: AppColors.navyBlue, fontSize: 15, fontWeight: FontWeight.w600)),
        ]),
      ),
    ]);
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;
  const _MenuTile({required this.icon, required this.label, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.navyBlue;
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 15)),
      trailing: danger ? null : const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.skyBlue),
      onTap: onTap,
    );
  }
}

// ─── Transfer View ────────────────────────────────────────────────────────────
class TransferView extends StatefulWidget {
  const TransferView({super.key});

  @override
  State<TransferView> createState() => _TransferViewState();
}

class _TransferViewState extends State<TransferView> {
  final _formKey     = GlobalKey<FormState>();
  final _recipientCtrl = TextEditingController();
  final _amountCtrl    = TextEditingController();
  final _noteCtrl      = TextEditingController();

  @override
  void dispose() {
    _recipientCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    final wallet = context.read<WalletController>();
    final amount = double.parse(_amountCtrl.text.trim());
    await wallet.transfer(
      recipient: _recipientCtrl.text.trim(),
      amount: amount,
      note: _noteCtrl.text.trim(),
    );
  }

  void _setAmount(double amount) {
    setState(() => _amountCtrl.text = amount.toStringAsFixed(0));
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
  }) {
    return InputDecoration(
      labelText: required ? '$label *' : label,
      labelStyle: TextStyle(
        color: AppColors.navyBlue.withOpacity(0.6),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.navyBlue.withOpacity(0.3), fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.skyBlue, size: 20),
      filled: true,
      fillColor: AppColors.cream,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.lightBlue.withOpacity(0.4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.lightBlue.withOpacity(0.4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.skyBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger, width: 2),
      ),
      errorStyle: const TextStyle(color: AppColors.danger, fontSize: 11),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletController>();

    if (wallet.transferSuccess) {
      return Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          child: _SuccessView(
            onDone: () {
              wallet.resetTransfer();
              Navigator.pop(context);
            },
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Transfer Balance'),
        leading: BackButton(color: AppColors.navyBlue),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Balance card
              GradientCard(
                colors: const [AppColors.navyBlue, AppColors.skyBlue],
                child: Column(children: [
                  Text(
                    'Available Balance',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'EGP ${wallet.balance.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700),
                  ),
                ]),
              ),
              const SizedBox(height: 24),

              // Required note
              Row(children: [
                Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  'Fields marked with * are required',
                  style: TextStyle(color: AppColors.navyBlue.withOpacity(0.5), fontSize: 12),
                ),
              ]),
              const SizedBox(height: 16),

              // ── Recipient (Required) ──
              TextFormField(
                controller: _recipientCtrl,
                style: const TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w600),
                decoration: _fieldDecoration(
                  label: 'Recipient',
                  hint: 'Phone number or Rider ID',
                  icon: Icons.person_search_outlined,
                  required: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Recipient is required';
                  if (v.trim().length < 5) return 'Enter a valid phone number or Rider ID';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Amount (Required) ──
              TextFormField(
                controller: _amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w600),
                decoration: _fieldDecoration(
                  label: 'Amount',
                  hint: '0.00',
                  icon: Icons.payments_outlined,
                  required: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Amount is required';
                  final amount = double.tryParse(v.trim());
                  if (amount == null || amount <= 0) return 'Enter a valid amount';
                  if (amount > wallet.balance) return 'Insufficient balance';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Note (Optional) ──
              TextFormField(
                controller: _noteCtrl,
                style: const TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w600),
                decoration: _fieldDecoration(
                  label: 'Note',
                  hint: 'Add a note... (optional)',
                  icon: Icons.note_outlined,
                ),
              ),
              const SizedBox(height: 20),

              // Quick amounts
              const Text(
                'Quick Amount',
                style: TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [10.0, 25.0, 50.0, 100.0].map((v) {
                  final selected = _amountCtrl.text == v.toStringAsFixed(0);
                  return GestureDetector(
                    onTap: () => _setAmount(v),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 72, height: 44,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.navyBlue : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? AppColors.navyBlue : AppColors.lightBlue.withOpacity(0.5),
                        ),
                        boxShadow: selected
                            ? [BoxShadow(color: AppColors.navyBlue.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 4))]
                            : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'EGP ${v.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.navyBlue,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (wallet.transferError != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        wallet.transferError!,
                        style: const TextStyle(color: AppColors.danger, fontSize: 13),
                      ),
                    ),
                  ]),
                ),
              ],

              const SizedBox(height: 28),
              AppButton(
                label: 'Send Transfer',
                isLoading: wallet.isTransferLoading,
                onTap: _handleTransfer,
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final VoidCallback onDone;
  const _SuccessView({required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle, color: AppColors.success, size: 60),
          ),
          const SizedBox(height: 24),
          const Text('Transfer Successful!', style: AppTextStyles.heading),
          const SizedBox(height: 8),
          Text('Transfer has been sent', style: AppTextStyles.muted),
          const SizedBox(height: 48),
          AppButton(label: 'Done', onTap: onDone),
        ]),
      ),
    );
  }
}

// ─── Notifications View ───────────────────────────────────────────────────────
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<NotificationController>();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: BackButton(color: AppColors.navyBlue),
        actions: [
          TextButton(
            onPressed: ctrl.markAllRead,
            child: const Text('Mark all read', style: TextStyle(color: AppColors.skyBlue, fontSize: 12)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        itemCount: ctrl.notifications.length,
        itemBuilder: (_, i) {
          final n = ctrl.notifications[i];
          return _NotifTile(notif: n, onTap: () => ctrl.markRead(i));
        },
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final AppNotification notif;
  final VoidCallback onTap;
  const _NotifTile({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    switch (notif.type) {
      case NotifType.credit: color = AppColors.success; icon = Icons.arrow_downward; break;
      case NotifType.debit:  color = AppColors.danger;  icon = Icons.arrow_upward;   break;
      case NotifType.info:   color = AppColors.skyBlue; icon = Icons.info_outline;   break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.white : AppColors.lightBlue.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: notif.isRead ? null : Border.all(color: AppColors.lightBlue.withOpacity(0.4)),
          boxShadow: [BoxShadow(color: AppColors.navyBlue.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(
                notif.title,
                style: TextStyle(
                  color: AppColors.navyBlue,
                  fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              if (!notif.isRead)
                Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.skyBlue, shape: BoxShape.circle)),
            ]),
            const SizedBox(height: 4),
            Text(notif.body, style: TextStyle(color: AppColors.navyBlue.withOpacity(0.6), fontSize: 12, height: 1.4)),
            const SizedBox(height: 6),
            Text(notif.time, style: TextStyle(color: AppColors.navyBlue.withOpacity(0.35), fontSize: 11)),
          ])),
        ]),
      ),
    );
  }
}

// ─── Favorite Bus View ────────────────────────────────────────────────────────
class FavoriteBusView extends StatelessWidget {
  const FavoriteBusView({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl    = context.watch<BusController>();
    final favBus  = ctrl.favoriteBus;
    final recents = ctrl.recentBuses;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Favorite & Recent Buses'),
        leading: BackButton(color: AppColors.navyBlue),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            if (favBus != null) _FavoriteBusCard(bus: favBus),
            const SizedBox(height: 26),
            const Text('Recently Used', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 14),
            ...recents.map((b) => _BusTile(bus: b)),
            const SizedBox(height: 26),
            const Text('All Available Lines', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 14),
            ...ctrl.allBuses.map((b) => _LineTile(bus: b)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _FavoriteBusCard extends StatelessWidget {
  final Bus bus;
  const _FavoriteBusCard({required this.bus});

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      colors: const [AppColors.navyBlue, AppColors.skyBlue],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.star, color: Colors.amber, size: 22),
          const SizedBox(width: 8),
          Text('Favorite Bus', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14)),
        ]),
        const SizedBox(height: 14),
        Text('Bus #${bus.id}', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('${bus.line} — ${bus.route}', style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 16),
        Wrap(spacing: 10, children: [
          _InfoChip(label: 'Driver: ${bus.driver}'),
          _InfoChip(label: 'EGP ${bus.price.toStringAsFixed(2)}'),
        ]),
        if (bus.departures.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text('Next departures', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 8),
          Row(children: bus.departures.map((t) => Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          )).toList()),
        ],
      ]),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }
}

class _BusTile extends StatelessWidget {
  final Bus bus;
  const _BusTile({required this.bus});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        Container(
          width: 46, height: 46,
          decoration: BoxDecoration(color: AppColors.lightBlue.withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.directions_bus, color: AppColors.navyBlue, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bus #${bus.id} · ${bus.line}', style: AppTextStyles.bodyBold),
          const SizedBox(height: 2),
          Text(bus.route, style: AppTextStyles.muted),
          if (bus.lastUsed != null) ...[
            const SizedBox(height: 2),
            Text('Last used: ${bus.lastUsed}', style: TextStyle(color: AppColors.navyBlue.withOpacity(0.4), fontSize: 11)),
          ],
        ])),
        Text('EGP ${bus.price.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w700, fontSize: 13)),
      ]),
    );
  }
}

class _LineTile extends StatelessWidget {
  final Bus bus;
  const _LineTile({required this.bus});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.navyBlue, borderRadius: BorderRadius.circular(12)),
          alignment: Alignment.center,
          child: Text(bus.lineNumber, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(bus.route, style: AppTextStyles.bodyBold),
          const SizedBox(height: 2),
          Text('${bus.busCount} buses', style: AppTextStyles.muted),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('EGP ${bus.price.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.navyBlue, fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(height: 4),
          Icon(bus.isFavorite ? Icons.star : Icons.star_border, color: bus.isFavorite ? Colors.amber : AppColors.skyBlue, size: 18),
        ]),
      ]),
    );
  }
}
