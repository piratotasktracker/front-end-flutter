import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:front_end_flutter_tracker/bloc/session/session_cubit.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //TODO: doublecheck on dark mode colors
  await DependencyInjectionManager.initDependencies(Brightness.light);
  final session = DependencyInjectionManager.sl<SessionCubit>();
  if (session.state.hasToken) {
    session.load();
  }
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: DependencyInjectionManager.sl<SessionCubit>(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Pirato',
        theme: AppTheme.theme(DependencyInjectionManager.sl<IAppColorScheme>()),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        routerConfig: DependencyInjectionManager.sl<GoRouter>(),
      ),
    );
  }
}
