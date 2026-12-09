import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:notice101/core/theme/app_spacing.dart';
import 'package:notice101/core/widgets/app_empty_view.dart';
import 'package:notice101/features/notices/presentation/screens/notices_screen.dart';
import 'package:notice101/shared/widgets/app_scaffold.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

abstract final class AppRoutes {
  static const String notices = '/';
  static const String noticesName = 'notices';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.notices,
    debugLogDiagnostics: kDebugMode,
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        name: AppRoutes.noticesName,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
    errorBuilder: (context, state) => const _RouteNotFoundScreen(),
  );
}

class _RouteNotFoundScreen extends StatelessWidget {
  const _RouteNotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screen),
        child: Center(
          child: AppEmptyView(
            icon: Icons.link_off_rounded,
            title: context.tr('route.notFoundTitle'),
            description: context.tr('route.notFoundDescription'),
            action: AppPrimaryAction(
              label: context.tr('app.title'),
              icon: Icons.arrow_back_rounded,
              onPressed: () => context.go(AppRoutes.notices),
            ),
          ),
        ),
      ),
    );
  }
}
