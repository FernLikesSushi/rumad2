import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Always mounted so its space stays reserved — nothing around it jumps.
/// [show] fades it in only after [delay] (fast replies never flash it) and
/// fades it out immediately.
class Spinner extends StatefulWidget {
  const Spinner({
    super.key,
    this.show = true,
    this.delay = Duration.zero,
    this.size = 32,
  });

  final bool show;
  final Duration delay;
  final double size;

  @override
  State<Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<Spinner> {
  late bool _visible;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _visible = widget.show && widget.delay == Duration.zero;
    if (widget.show && widget.delay > Duration.zero) _arm();
  }

  @override
  void didUpdateWidget(covariant Spinner old) {
    super.didUpdateWidget(old);
    if (widget.show == old.show) return;
    _timer?.cancel();
    if (!widget.show) {
      setState(() => _visible = false);
    } else if (widget.delay == Duration.zero) {
      setState(() => _visible = true);
    } else {
      _arm();
    }
  }

  void _arm() {
    _timer = Timer(widget.delay, () {
      if (!mounted) return;
      setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      // Only build the indeterminate indicator while visible (the opacity
      // change still fades it in): this widget stays mounted to reserve
      // its space, and a hidden CircularProgressIndicator would tick
      // forever.
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: _visible
            ? const CircularProgressIndicator(strokeWidth: 3)
            : const SizedBox.shrink(),
      ),
    );
  }
}
