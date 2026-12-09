import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice101/core/errors/app_failure.dart';
import 'package:notice101/core/widgets/app_error_view.dart';

class NoticeErrorState extends StatelessWidget {
  const NoticeErrorState({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final AppFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppErrorView(
      title: context.tr('error.title'),
      description: context.tr(failure.messageKey),
      retryLabel: context.tr('actions.retry'),
      onRetry: onRetry,
      icon: failure.type == AppErrorType.network
          ? Icons.wifi_off_rounded
          : Icons.error_outline_rounded,
    );
  }
}
