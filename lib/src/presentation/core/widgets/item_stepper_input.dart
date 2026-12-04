import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../../../core/extensions/app_localization.dart';
import '../../../core/utils/digits.dart';
import '../theme/theme.dart';

/// A minus / value / plus stepper for an integer quantity.
///
/// With [editable] the value can also be typed (counting stock means jumping
/// from 0 to 12); it is then kept within [min] and [max].
class ItemStepperInput extends StatelessWidget {
  const ItemStepperInput({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.min = 1,
    this.max,
    this.enabled = true,
    this.editable = false,
    this.semanticLabel,
  });

  final bool enabled;

  /// Lets the user type the value instead of only stepping it.
  final bool editable;

  /// Names the typeable value for screen readers.
  final String? semanticLabel;
  final int quantity;
  final ValueChanged<int> onChanged;
  final int? min;
  final int? max;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    final canDecrement = enabled && (min == null || quantity > min!);
    final canIncrement = enabled && (max == null || quantity < max!);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _StepperButton(
          icon: Icons.remove_rounded,
          enabled: canDecrement,
          onTap: () => onChanged(quantity - 1),
        ),
        Gap(spacing.s8),
        if (editable)
          _EditableValue(
            value: quantity,
            min: min ?? 0,
            max: max,
            enabled: enabled,
            semanticLabel: semanticLabel,
            onChanged: onChanged,
          )
        else
          Container(
            width: spacing.s44,
            height: spacing.s36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: color.borderSubtle),
              borderRadius: BorderRadius.circular(radius.r12),
            ),
            child: Text(
              context.numbers.number(quantity),
              style: context.textStyle.bodyMedium.copyWith(
                color: color.text.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        Gap(spacing.s8),
        _StepperButton(
          icon: Icons.add_rounded,
          enabled: canIncrement,
          onTap: () => onChanged(quantity + 1),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius.r12),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(radius.r12),
        child: Container(
          width: spacing.s36,
          height: spacing.s36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: color.borderSubtle),
            borderRadius: BorderRadius.circular(radius.r12),
          ),
          child: Icon(icon, size: spacing.s20, color: color.text.secondary),
        ),
      ),
    );
  }
}

/// The typeable value box of an [ItemStepperInput].
class _EditableValue extends StatefulWidget {
  const _EditableValue({
    required this.value,
    required this.min,
    required this.max,
    required this.enabled,
    required this.semanticLabel,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int? max;
  final bool enabled;
  final String? semanticLabel;
  final ValueChanged<int> onChanged;

  @override
  State<_EditableValue> createState() => _EditableValueState();
}

class _EditableValueState extends State<_EditableValue> {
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
  void didUpdateWidget(_EditableValue old) {
    super.didUpdateWidget(old);
    // WHY compare with the text: typing already updates the value, so the
    // text matches and is left alone (rewriting it would fight the caret). A
    // stepper tap while the field is focused changes the value but not the
    // text, so it must be written through.
    if (old.value != widget.value &&
        Digits.parseInt(_controller.text) != widget.value) {
      _syncText();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _syncText() {
    final text = Digits.localize('${widget.value}', context.languageCode);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _onTyped(String text) {
    // WHY Digits: the user may type Bangla digits, which int.tryParse rejects.
    final parsed = Digits.parseInt(text);
    if (parsed == null) return;
    final max = widget.max;
    final upper = max == null ? parsed : parsed.clamp(widget.min, max);
    widget.onChanged(upper < widget.min ? widget.min : upper);
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    OutlineInputBorder border(Color c, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius.r12),
      borderSide: BorderSide(color: c, width: width),
    );

    return SizedBox(
      width: spacing.s44,
      height: spacing.s36,
      child: Semantics(
        label: widget.semanticLabel,
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          enabled: widget.enabled,
          // WHY expands: otherwise the outline hugs the text line instead of
          // filling the box.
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
          style: context.textStyle.bodyMedium.copyWith(
            color: color.text.primary,
            fontWeight: FontWeight.bold,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.zero,
            enabledBorder: border(color.borderSubtle, 0.5),
            disabledBorder: border(color.borderSubtle, 0.5),
            focusedBorder: border(color.borderBrandFocus, 1),
          ),
        ),
      ),
    );
  }
}
