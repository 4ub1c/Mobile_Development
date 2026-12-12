import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/app_preferences.dart';
import '../../data/db_provider.dart';
import 'cubit/main_screen_cubit.dart';
import 'main_screen.dart';

class MainScreenProvider extends StatelessWidget {
  const MainScreenProvider({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MainScreenCubit>(
      create: (context) => MainScreenCubit(
        DBProvider.instance,
        AppPreferences(),
      )..initialize(),
      child: const MainScreen(),
    );
  }
}
