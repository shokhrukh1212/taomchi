import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/config/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await initSupabase();
  runApp(const MbpApp());
}

class MbpApp extends StatelessWidget {
  const MbpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'MBP',
      debugShowCheckedModeBanner: false,
      home: _ConnectionTestScreen(),
    );
  }
}

/// Temporary screen to verify Supabase connection.
/// Will be replaced by the actual app shell in Phase 4.
class _ConnectionTestScreen extends StatefulWidget {
  const _ConnectionTestScreen();

  @override
  State<_ConnectionTestScreen> createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<_ConnectionTestScreen> {
  String _status = 'Testing connection...';

  @override
  void initState() {
    super.initState();
    _testConnection();
  }

  Future<void> _testConnection() async {
    try {
      final categories = await supabase.from('categories').select();
      setState(() {
        _status = 'Connected! ${categories.length} categories loaded.';
      });
    } catch (e) {
      setState(() {
        _status = 'Connection failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF5E6),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'MBP',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE07A5F),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  color: Color(0xFF333333),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
