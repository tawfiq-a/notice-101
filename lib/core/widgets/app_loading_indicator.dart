import 'package:flutter/material.dart';
import 'package:notice101/core/extensions/context_extensions.dart';

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.size = 18,
    this.strokeWidth = 2.2,
    this.color,
    this.semanticsLabel,
  });

  final double size;
  final double strokeWidth;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        color: color ?? context.palette.primary,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}
