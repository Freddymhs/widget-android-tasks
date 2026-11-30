import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../3_utils/daily_view_constants.dart';
import '../bloc/daily_view/daily_view_cubit.dart';
import '../widgets/daily_view/daily_view_body.dart';
import '../widgets/daily_view/daily_view_format.dart';

class DailyViewScreen extends StatefulWidget {
  const DailyViewScreen({super.key});

  @override
  State<DailyViewScreen> createState() => _DailyViewScreenState();
}

class _DailyViewScreenState extends State<DailyViewScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
    _timer = Timer.periodic(
      DailyViewConstants.refreshInterval,
      (_) => unawaited(_reload()),
    );
  }

  Future<void> _reload() => context.read<DailyViewCubit>().load();

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DailyViewCubit, DailyViewState>(
      builder: (context, state) {
        final loadedAt = state.loadedAt;
        final view = state.view;
        return Scaffold(
          appBar: AppBar(
            title: const Text(DailyViewStrings.title),
            actions: [
              if (loadedAt != null)
                Center(
                  child: Text(
                    '${DailyViewStrings.updated} '
                    '${formatTime(loadedAt)}',
                  ),
                ),
              IconButton(
                tooltip: DailyViewStrings.refresh,
                icon: const Icon(Icons.refresh),
                onPressed: state.loading ? null : _reload,
              ),
            ],
            bottom: state.loading
                ? const PreferredSize(
                    preferredSize: Size.zero,
                    child: LinearProgressIndicator(),
                  )
                : null,
          ),
          body: Column(
            children: [
              if (state.failed) const Text(DailyViewStrings.buildFailed),
              if (view != null && loadedAt != null)
                Expanded(child: DailyViewBody(view: view, now: loadedAt)),
            ],
          ),
        );
      },
    );
  }
}
