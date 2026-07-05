import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/glass_card.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Us')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Get in Touch', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                _link(context, Icons.email_rounded, 'contact@worldverse.app',
                    'mailto:contact@worldverse.app'),
                _link(context, Icons.code_rounded, 'GitHub', 'https://github.com/YOUR_GITHUB/worldverse'),
                _link(context, Icons.chat_rounded, 'Discord Community', 'https://discord.gg/YOUR_INVITE'),
                _link(context, Icons.alternate_email_rounded, '@WorldVerseApp on X', 'https://x.com/YOUR_HANDLE'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send Feedback', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Your email'),
                    validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 5,
                    decoration: const InputDecoration(labelText: 'Message, bug report, or feature request'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Message cannot be empty' : null,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.send_rounded),
                    label: const Text('Send via Email'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final subject = Uri.encodeComponent('WorldVerse Feedback');
    final body = Uri.encodeComponent(
      'From: ${_emailController.text}\n\n${_messageController.text}',
    );
    launchUrl(Uri.parse('mailto:contact@worldverse.app?subject=$subject&body=$body'));
  }

  Widget _link(BuildContext context, IconData icon, String label, String url) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }
}
