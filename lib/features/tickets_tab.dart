import 'package:flutter/material.dart';
import 'package:rider_app/features/main/bottom_nav_bar.dart';
import 'package:rider_app/features/main/bottom_nav_controller.dart';

class Ticketstab extends StatefulWidget {
  const Ticketstab({super.key});

  @override
  State<Ticketstab> createState() => _TicketstabState();
}

class _TicketstabState extends State<Ticketstab> {
  final ScrollController _controller = ScrollController();

  late final BottomBarVisibilityController _bottomBarController =
      BottomBarVisibilityController(controller: _controller);

  @override
  void dispose() {
    _bottomBarController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: ListView(
        controller: _controller,
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 40),
          Center(child: Text("Tickets Tab")),
          SizedBox(height: 800),
        ],
      ),
    );
  }
}