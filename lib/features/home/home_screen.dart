import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../universal_input/universal_input_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            onPressed: () => context.push('/ai-chat'),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () => context.push('/calendar'),
          ),
        ],
      ),
      body: const UniversalInputScreen(),
      drawer: Drawer(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.notes),
              title: const Text('Catatan'),
              onPressed: () => context.push('/notes'),
            ),
            ListTile(
              leading: const Icon(Icons.check_box),
              title: const Text('To-Do'),
              onPressed: () => context.push('/todo'),
            ),
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text('Pengeluaran'),
              onPressed: () => context.push('/expense'),
            ),
            ListTile(
              leading: const Icon(Icons.alarm),
              title: const Text('Pengingat'),
              onPressed: () => context.push('/reminder'),
            ),
          ],
        ),
      ),
    );
  }
}