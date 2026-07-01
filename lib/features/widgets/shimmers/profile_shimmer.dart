import 'package:flutter/material.dart';
import 'package:rider_app/features/widgets/shimmer_box.dart';

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        const SizedBox(height: 30),

        // avatar
        Center(child: ShimmerBox.circle(size: 120)),

        const SizedBox(height: 30),

        // name/email rows
        _row(),
        _row(),
        _row(),

        const SizedBox(height: 30),

        // card
        const ShimmerBox(width: double.infinity, height: 140),

        const SizedBox(height: 16),
      ],
    );
  }

  Widget _row() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ShimmerBox(width: 40, height: 40),
          SizedBox(width: 12),
          Expanded(child: ShimmerBox(width: double.infinity, height: 18)),
        ],
      ),
    );
  }
}