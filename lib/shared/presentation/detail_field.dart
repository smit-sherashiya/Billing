import 'package:flutter/material.dart';

class DetailField extends StatelessWidget {
  const DetailField({
    required this.label,
    required this.value,
    super.key,
    this.masked = false,
  });

  final String label;
  final String? value;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final display = value == null || value!.isEmpty
        ? '—'
        : masked
        ? _mask(value!)
        : value!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 180,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              display,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  String _mask(String input) {
    if (input.length <= 4) {
      return '••••';
    }
    return '${'•' * (input.length - 4)}${input.substring(input.length - 4)}';
  }
}
