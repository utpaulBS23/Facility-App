import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/extensions/app_localization.dart';
import '../../../core/utils/digits.dart';
import '../theme/theme.dart';

/// A minus / typed value / plus control for a whole quantity.
///
/// WHY not [ItemStepperInput]: that one only shows the number. Counting stock
/// means jumping from 0 to 12, so the value must also be typeable.
class QuantityStepperField extends StatefulWidget {
  const QuantityStepperField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.enabled = true,
    this.semanticLabel,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;
  final bool enabled;

  /// Names the field for screen readers, e.g. "Consumed for Hand Wash".
  final String? semanticLabel;

  @override
  State<QuantityStepperField> createState() => _QuantityStepperFieldState();
}

class _QuantityStepperFieldState extends State<QuantityStepperField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      // WHY: leaving the field snaps a blank or out-of-range entry back.
      if (!_focus.hasFocus) _syncText();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // WHY here: the digits follow the app language, which needs the context.
    if (!_seeded) {
      _seeded = true;
      _syncText();
    }
  }

  @override
  void didUpdateWidget(QuantityStepperField old) {
    super.didUpdateWidget(old);
    // WHY not while focused: rewriting the text under the caret would fight
    // the user's typing; the stepper buttons unfocus first.
    if (old.value != widget.value && !_focus.hasFocus) _syncText();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _syncText() {
    _controller.text = Digits.localize('${widget.value}', context.languageCode);
  }

  int _clamp(int v) {
    final max = widget.max;
    final upper = max == null ? v : v.clamp(widget.min, max);

    return upper < widget.min ? widget.min : upper;
  }

  void _step(int by) {
    _focus.unfocus();
    widget.onChanged(_clamp(widget.value + by));
  }

  void _onTyped(String text) {
    // WHY Digits: the user may type Bangla digits, which int.tryParse rejects.
    final parsed = Digits.parseInt(text);
    if (parsed != null) widget.onChanged(_clamp(parsed));
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final canDecrement = widget.enabled && widget.value > widget.min;
    final canIncrement =
        widget.enabled && (widget.max == null || widget.value < widget.max!);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: context.locale.decrease,
          onTap: canDecrement ? () => _step(-1) : null,
        ),
        SizedBox(
          width: spacing.s56,
          child: Semantics(
            label: widget.semanticLabel,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9০-৯]')),
              ],
              onChanged: _onTyped,
              style: context.textStyle.titleMedium.copyWith(
                color: color.text.primary,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: color.borderBrand),
                ),
                contentPadding: EdgeInsets.symmetric(vertical: spacing.s8),
              ),
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          tooltip: context.locale.increase,
          onTap: canIncrement ? () => _step(1) : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final enabled = onTap != null;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: spacing.s36,
          height: spacing.s36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: enabled ? color.borderBrand : color.border,
            ),
          ),
          child: Icon(
            icon,
            size: spacing.s20,
            color: enabled ? color.primary : color.text.disabled,
          ),
        ),
      ),
    );
  }
}
