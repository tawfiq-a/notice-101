import 'package:flutter/material.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_view.dart';
import 'package:notice101/shared/widgets/app_scaffold.dart';

class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(safeAreaBottom: false, body: NoticesView());
  }
}
