import 'package:flutter/material.dart';
import 'package:ubuntu/utils/colors.dart';
class CustomDivider extends StatelessWidget {
  const CustomDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: dividerColor,
      height: 0.5,
      thickness: 0.7,

    );
  }
}