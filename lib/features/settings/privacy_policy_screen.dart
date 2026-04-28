import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;

    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text(
            '''
Privacy Policy

We collect personal information such as your name, email address, phone number, and profile image to provide and improve our services.

Your data is securely stored using third-party services including Supabase.

We use your information to:
• Create and manage your account
• Provide transportation services
• Improve user experience

We do not sell your personal data.

We may share data with trusted providers only to operate the app.

You have the right to:
• Access your data
• Update your information
• Request deletion

Contact us at: ------@email.com
            ''',
            style: style,
          ),
        ),
      ),
    );
  }
}