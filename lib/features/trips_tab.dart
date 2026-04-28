import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rider_app/core/ui_constants.dart';
import 'package:rider_app/features/main/bottom_nav_bar.dart';

import 'package:flutter/material.dart';
import 'package:rider_app/core/ui_constants.dart';

class TripsTab extends StatelessWidget {
  final ScrollController scrollController;

  const TripsTab({super.key, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: ListView(
        controller: scrollController,
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 40),
          Center(child: Text("Trips Tab")),
          SizedBox(height: 800),
        ],
      ),
    );
  }
}