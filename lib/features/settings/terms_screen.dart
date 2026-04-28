import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;

    return Scaffold(
      appBar: AppBar(title: const Text("Terms of Service")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
Terms of Service

By using this app, you agree to:

• Provide accurate account information
• Keep your account secure
• Not misuse the application

We may:
• Suspend accounts violating rules
• Modify services at any time

We are not responsible for:
• Service interruptions
• Data loss beyond our control

Use the app at your own risk.
            ''',
            style: style,
          ),
        ),
      ),
    );
  }
}