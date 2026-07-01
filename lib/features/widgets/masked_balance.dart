import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/di.dart';
import 'package:rider_app/cubit/balance_pin/balance_pin_cubit.dart';
import 'package:rider_app/cubit/balance_pin/balance_pin_state.dart';

class MaskedBalance extends StatelessWidget {
  const MaskedBalance({
    super.key,
    required this.profileId,
    required this.formattedBalance,
    this.textStyle,
  });

  final String profileId;
  final String formattedBalance;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<BalancePinCubit>()..checkStatus(profileId),
      child: _MaskedBalanceView(
        profileId: profileId,
        formattedBalance: formattedBalance,
        textStyle: textStyle,
      ),
    );
  }
}

class _MaskedBalanceView extends StatelessWidget {
  const _MaskedBalanceView({
    required this.profileId,
    required this.formattedBalance,
    this.textStyle,
  });

  final String profileId;
  final String formattedBalance;
  final TextStyle? textStyle;

  Future<void> _handleTap(BuildContext context, BalancePinState state) async {
    final cubit = context.read<BalancePinCubit>();
    if (state is PinNotSet) {
      await _showSetPinSheet(context, cubit, profileId);
    } else if (state is PinLocked || state is PinError) {
      await _showUnlockSheet(context, cubit, profileId);
    }
    // PinUnlocked / PinChecking: tap does nothing
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BalancePinCubit, BalancePinState>(
      listener: (context, state) {
        if (state is PinError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        final revealed = state is PinUnlocked;
        return GestureDetector(
          onTap: () => _handleTap(context, state),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                revealed ? formattedBalance : '•••••',
                style: textStyle,
              ),
              const SizedBox(width: 6),
              Icon(
                revealed ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
                size: 18,
              ),
            ],
          ),
        );
      },
    );
  }
}

Future<void> _showUnlockSheet(
  BuildContext context,
  BalancePinCubit cubit,
  String profileId,
) {
  final controller = TextEditingController();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter PIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  cubit.unlock(profileId, controller.text.trim());
                },
                child: const Text('Unlock'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );
}

Future<void> _showSetPinSheet(
  BuildContext context,
  BalancePinCubit cubit,
  String profileId,
) {
  final controller = TextEditingController();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Set a PIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text(
              'Used to reveal your balance',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  cubit.setPin(profileId, controller.text.trim());
                },
                child: const Text('Save PIN'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    },
  );
}