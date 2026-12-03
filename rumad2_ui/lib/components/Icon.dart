import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The app's dog logo, from `assets/logo_orignal.svg`.
class RumadIcon extends StatelessWidget {
  const RumadIcon({super.key, this.size});

  /// Width and height; null sizes to the parent.
  final double? size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/logo.svg',
      width: size,
      height: size,
      semanticsLabel: 'RUMAD+2',
    );
  }
}
