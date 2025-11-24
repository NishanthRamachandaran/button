import 'package:flutter/material.dart';

const String defaultRecipient = 'support@dukhanbank.com';

class ComposeResult {
  final String to;
  final String subject;
  final String body;
  ComposeResult({required this.to, required this.subject, required this.body});
}

class ComposeEmailSheet extends StatefulWidget {
  const ComposeEmailSheet({super.key});
  @override
  State<ComposeEmailSheet> createState() => _ComposeEmailSheetState();
}

class _ComposeEmailSheetState extends State<ComposeEmailSheet> {
  final _toController = TextEditingController(text: defaultRecipient);
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  @override
  void dispose() {
    _toController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _send() {
    final to = _toController.text.trim();
    final subject = _subjectController.text.trim();
    final body = _bodyController.text.trim();
    if (to.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Recipient cannot be empty')));
      return;
    }
    Navigator.of(context).pop(ComposeResult(to: to, subject: subject, body: body));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(4)))),
            const SizedBox(height: 12),
            TextField(controller: _toController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'To', prefixIcon: Icon(Icons.alternate_email))),
            const SizedBox(height: 8),
            TextField(controller: _subjectController, decoration: const InputDecoration(labelText: 'Subject', prefixIcon: Icon(Icons.subject))),
            const SizedBox(height: 8),
            Expanded(child: TextField(controller: _bodyController, maxLines: null, expands: true, decoration: const InputDecoration(labelText: 'Message', alignLabelWithHint: true))),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel'))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: _send, child: const Text('Send'))),
            ])
          ]),
        ),
      ),
    );
  }
}
