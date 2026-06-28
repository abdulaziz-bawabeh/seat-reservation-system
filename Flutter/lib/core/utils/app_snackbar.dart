import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: isError ? AppColors.danger : AppColors.dark,
      content: Text(message),
    ),
  );
}
