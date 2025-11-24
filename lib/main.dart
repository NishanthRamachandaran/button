import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'compose_email_sheet.dart';
import 'email_launcher.dart';

const String defaultRecipient = 'support@dukhanbank.com';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bank App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo)),
      home: const ReachUsLandingScreen(),
    );
  }
}

class ReachUsLandingScreen extends StatefulWidget {
  const ReachUsLandingScreen({super.key});
  @override
  State<ReachUsLandingScreen> createState() => _ReachUsLandingScreenState();
}

class _ReachUsLandingScreenState extends State<ReachUsLandingScreen> with WidgetsBindingObserver {
  DateTime? _lastLaunchedEmailAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _lastLaunchedEmailAt != null) {
      final elapsed = DateTime.now().difference(_lastLaunchedEmailAt!);
      if (elapsed.inSeconds < 300) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Returned from email application.')));
        _lastLaunchedEmailAt = null;
      }
    }
  }

  Future<void> _onEmailUsTap() async {
    final ComposeResult? composeResult = await showModalBottomSheet<ComposeResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ComposeEmailSheet(),
    );

    if (composeResult == null) return; // cancelled

    final debug = <String>[];
    try {
      final launched = await EmailLauncher.composeEmail(
        to: composeResult.to,
        subject: composeResult.subject,
        body: composeResult.body,
        debugReasons: debug,
      );

      if (launched) {
        _lastLaunchedEmailAt = DateTime.now();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opened email application.')));
      } else {
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('No email application'),
            content: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('No email application configured. Please set up your email account. (MSG014)'),
                const SizedBox(height: 12),
                const Text('Debug info:'),
                const SizedBox(height: 6),
                Text(debug.isEmpty ? 'No debug info.' : debug.join('\n'), style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                const Text('Screenshot (if needed):'),
                const SizedBox(height: 4),
                const Text('sandbox:/mnt/data/9cc88709-764a-4bae-be9d-745b1c8f6cfd.png', style: TextStyle(fontSize: 12))
              ]),
            ),
            actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
          ),
        );
      }
    } catch (e) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Something went wrong'),
          content: Text('Something went wrong. Please try again later.\n\n$e'),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK'))],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reach Us'), centerTitle: true),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: const Icon(Icons.mail_outline, size: 36),
            title: const Text('Email Us'),
            subtitle: const Text('Contact bank support via email'),
            trailing: ElevatedButton(onPressed: _onEmailUsTap, child: const Text('Contact')),
            onTap: _onEmailUsTap,
          ),
        ),
      ),
    );
  }
}
