import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class UniversalInputScreen extends ConsumerStatefulWidget {
  const UniversalInputScreen({super.key});

  @override
  ConsumerState<UniversalInputScreen> createState() => _UniversalInputScreenState();
}

class _UniversalInputScreenState extends ConsumerState<UniversalInputScreen> {
  final TextEditingController _inputController = TextEditingController();

  void _submitInput() {
    final text = _inputController.text.trim();
    if (text.isNotEmpty) {
      _inputController.clear();
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  decoration: const InputDecoration(
                    hintText: 'Ketik aktivitas atau catatan Anda di sini...',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _submitInput(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.mic),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _submitInput,
              ),
            ],
          ),
        ],
      ),
    );
  }
}