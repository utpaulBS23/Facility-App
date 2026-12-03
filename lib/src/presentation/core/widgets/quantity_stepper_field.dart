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
    this.highlighted = false,
    this.fieldWidth = 52,
    this.fontSize = 17,
    this.gap = 6,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int? max;
  final bool enabled;

  /// Names the field for screen readers, e.g. "Consumed for Hand Wash".
  final String? semanticLabel;

  /// Outlines the value in the brand colour (a changed or required value)
  /// instead of the neutral border.
  final bool highlighted;

  /// Width of the outlined value box; its height is fixed at the button size.
  final double fieldWidth;
  final double fontSize;

  /// Space between the buttons and the value box.
  final double gap;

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
    final color = context.color;
    final canDecrement = widget.enabled && widget.value > widget.min;
    final canIncrement =
        widget.enabled && (widget.max == null || widget.value < widget.max!);

    final outline = widget.highlighted ? color.primary : color.border;

    OutlineInputBorder border(Color c, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
      borderSide: BorderSide(color: c, width: width),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: context.locale.decrease,
          onTap: canDecrement ? () => _step(-1) : null,
        ),
        SizedBox(width: widget.gap),
        SizedBox(
          width: widget.fieldWidth,
          height: _StepButton.size,
          child: Semantics(
            label: widget.semanticLabel,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: widget.enabled,
              // WHY expands: otherwise the outline hugs the text line instead of
              // filling the 44px box.
              expands: true,
              maxLines: null,
              minLines: null,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9০-৯]')),
              ],
              onChanged: _onTyped,
              style: context.textStyle.titleMedium.copyWith(
                color: color.text.primary,
                fontSize: widget.fontSize,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: color.onPrimary,
                contentPadding: EdgeInsets.zero,
                enabledBorder: border(outline, 1.5),
                disabledBorder: border(color.border, 1.5),
                focusedBorder: border(color.borderBrandFocus, 2),
              ),
            ),
          ),
        ),
        SizedBox(width: widget.gap),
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

  /// Tap target of the round buttons, and the height of the value box.
  static const double size = 44;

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
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.onPrimary,
            border: Border.all(color: color.border),
          ),
          child: Icon(
            icon,
            size: spacing.s20,
            color: enabled ? color.text.primary : color.text.disabled,
          ),
        ),
      ),
    );
  }
}
