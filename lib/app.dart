import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'bloc/habits_bloc.dart';
import 'core/theme.dart';
import 'data/habit_repository.dart';
import 'ui/home/home_page.dart';

class RitimApp extends StatelessWidget {
  const RitimApp({super.key, required this.repository, this.clock});

  final HabitRepository repository;

  /// Testlerde sabit bir "bugün" vermek için.
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HabitsBloc(repository: repository, clock: clock)
        ..add(const HabitsStarted()),
      child: MaterialApp(
        title: 'Ritim',
        debugShowCheckedModeBanner: false,
        theme: RitimTheme.light(),
        darkTheme: RitimTheme.dark(),
        locale: const Locale('tr'),
        supportedLocales: const [Locale('tr'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomePage(),
      ),
    );
  }
}
