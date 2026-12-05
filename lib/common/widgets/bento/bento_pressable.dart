import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

/// Visual state handed to [BentoPressable.builder].
@immutable
class BentoInteractionState {
  const BentoInteractionState({
    required this.hovered,
    required this.focused,
    required this.pressed,
    required this.reduceMotion,
  });

  final bool hovered;
  final bool focused;
  final bool pressed;
  final bool reduceMotion;

  bool get isActive => hovered || focused || pressed;
}

/// Builds the surface painted by [BentoPressable].
typedef BentoWidgetBuilder = Widget Function(
  BuildContext context,
  BentoInteractionState state,
);

/// A keyboard- and screen-reader-friendly pressable surface.
///
/// It owns hover, focus and pressed state, exposes an ActivateIntent for
/// Enter/Space, and lets the caller paint the visible focus ring. Hover scale
/// is skipped when the platform asks for reduced motion.
class BentoPressable extends StatefulWidget {
  const BentoPressable({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.semanticHint,
    this.excludeChildSemantics = true,
    this.enableHoverScale = true,
    this.tooltip,
  });

  final BentoWidgetBuilder builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final String? semanticHint;
  final bool excludeChildSemantics;
  final bool enableHoverScale;
  final String? tooltip;

  @override
  State<BentoPressable> createState() => _BentoPressableState();
}

class _BentoPressableState extends State<BentoPressable> {
  late final FocusNode _focusNode;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _interactive => widget.onTap != null || widget.onLongPress != null;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: 'BentoPressable');
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted || _focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  void _setHovered(bool value) {
    if (!mounted || _hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final scale = !reduceMotion && widget.enableHoverScale && _interactive
        ? (_pressed
              ? 0.995
              : _hovered
              ? BentoTokens.hoverScale
              : 1.0)
        : 1.0;

    Widget child = AnimatedScale(
      scale: scale,
      duration: reduceMotion ? Duration.zero : BentoTokens.motionDuration,
      curve: Curves.easeOutCubic,
      child: widget.builder(
        context,
        BentoInteractionState(
          hovered: _hovered,
          focused: _focused,
          pressed: _pressed,
          reduceMotion: reduceMotion,
        ),
      ),
    );

    child = FocusableActionDetector(
      enabled: _interactive,
      focusNode: _focusNode,
      mouseCursor: _interactive ? SystemMouseCursors.click : MouseCursor.defer,
      onShowHoverHighlight: _interactive ? _setHovered : null,
      shortcuts: _interactive
          ? const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
              SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
            }
          : null,
      actions: _interactive
          ? <Type, Action<Intent>>{
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) {
                  widget.onTap?.call();
                  return null;
                },
              ),
            }
          : null,
      child: Semantics(
        container: true,
        button: widget.onTap != null,
        enabled: _interactive,
        label: widget.semanticLabel,
        hint: widget.semanticHint,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        excludeSemantics: widget.excludeChildSemantics,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: _interactive ? (_) => _setPressed(true) : null,
          onTapUp: _interactive ? (_) => _setPressed(false) : null,
          onTapCancel: _interactive ? () => _setPressed(false) : null,
          child: child,
        ),
      ),
    );

    if (widget.tooltip case final tooltip?) {
      child = Tooltip(message: tooltip, child: child);
    }
    return child;
  }
}
