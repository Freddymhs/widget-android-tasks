import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '2_application/bloc/daily_view/daily_view_cubit.dart';
import '2_application/screens/daily_view_screen.dart';
import '3_utils/config/theme.dart';
import '3_utils/daily_view_constants.dart';
import 'injection_container.dart';

/// App de escritorio: la vista diaria, de solo lectura.
class DesktopApp extends StatelessWidget {
  const DesktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: DailyViewStrings.title,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: BlocProvider(
        create: (_) => getIt<DailyViewCubit>(),
        child: const DailyViewScreen(),
      ),
    );
  }
}
