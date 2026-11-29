import 'package:flutter/material.dart';

class BiologyScreen extends StatelessWidget {
  const BiologyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AP Biology')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ListTile(
            title: const Text('Unit 1'),
            subtitle: const Text('Chemistry of Life'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const _BiologyUnitOneScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BiologyUnitOneScreen extends StatelessWidget {
  const _BiologyUnitOneScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unit 1')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          ListTile(title: Text('Chemistry of Life')),
          ListTile(
            title: Text('Topic 1.1 · Structure of Water and Hydrogen Bonding'),
          ),
        ],
      ),
    );
  }
}
