import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  final double fontSize;
  final bool isDarkMode;
  final void Function(double, bool) onChanged;

  const SettingsPage({
    super.key,
    required this.fontSize,
    required this.isDarkMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kích thước chữ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Slider(
            value: fontSize,
            min: 14,
            max: 30,
            divisions: 16,
            label: fontSize.toStringAsFixed(0),
            onChanged: (v) => onChanged(v, isDarkMode),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Chế độ tối'),
            value: isDarkMode,
            onChanged: (v) => onChanged(fontSize, v),
          ),
        ],
      ),
    );
  }
}
