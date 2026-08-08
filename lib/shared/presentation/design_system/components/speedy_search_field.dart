import 'package:flutter/material.dart';

import '../tokens/speedy_tokens.dart';

class SpeedySearchField extends StatefulWidget {
  const SpeedySearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText = 'Search',
    this.semanticLabel = 'Search',
    this.enabled = true,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final String semanticLabel;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  State<SpeedySearchField> createState() => _SpeedySearchFieldState();
}

class _SpeedySearchFieldState extends State<SpeedySearchField> {
  late TextEditingController _controller;

  bool get _ownsController => widget.controller == null;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void didUpdateWidget(covariant SpeedySearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller?.removeListener(_handleTextChanged);
    if (oldWidget.controller == null) {
      _controller
        ..removeListener(_handleTextChanged)
        ..dispose();
    }
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTextChanged);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.focusNode?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      textField: true,
      label: widget.semanticLabel,
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        enabled: widget.enabled,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          hintText: widget.hintText,
          errorText: widget.errorText,
          prefixIcon: const Icon(Icons.search, size: 19),
          suffixIcon: _controller.text.isEmpty || !widget.enabled
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: _clear,
                  icon: const Icon(Icons.close, size: 18),
                ),
          constraints: const BoxConstraints(
            minHeight: SpeedyLayout.controlHeight,
          ),
        ),
      ),
    );
  }
}
