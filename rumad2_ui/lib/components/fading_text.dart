import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Shows [texts] one at a time, fading between them.
class FadingText extends StatefulWidget {
  const FadingText({super.key, required this.texts, this.style});

  static const fade = Duration(seconds: 1);
  static const display = Duration(seconds: 8);

  final List<String> texts;
  final TextStyle? style;

  @override
  State<FadingText> createState() => _FadingTextState();
}

class _FadingTextState extends State<FadingText> {
  int _index = 0;
  bool _visible = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.texts.length > 1) _scheduleFadeOut();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _scheduleFadeOut() {
    _timer = Timer(FadingText.display, _scheduleFadeIn);
  }

  void _scheduleFadeIn() {
    setState(() => _visible = false);

    _timer = Timer(FadingText.fade, () {
      setState(() {
        _index = (_index + 1) % widget.texts.length;
        _visible = true;
      });
      _scheduleFadeOut();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.texts.isEmpty) return const SizedBox.shrink();
    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: FadingText.fade,
      curve: Curves.easeInOut,
      child: Text(
        widget.texts[_index % widget.texts.length],
        style: widget.style,
        textAlign: TextAlign.center,
      ),
    );
  }
}
