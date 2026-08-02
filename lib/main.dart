import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/theme/theme_model.dart';

import 'features/auth/data/datasources/auth_local_data_source.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/get_current_user_usecase.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/domain/usecases/register_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/checkers/presentation/screens/game_screen.dart';
import 'features/connect4/presentation/screens/game_screen.dart';
import 'features/home/presentation/screens/game_selection_screen.dart';
import 'features/home/presentation/screens/home_screen.dart';
import 'features/tictactoe/presentation/screens/camp_selection_screen.dart';
import 'features/tictactoe/presentation/screens/difficulty_screen.dart';
import 'features/tictactoe/presentation/screens/game_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/presentation/screens/stats_screen.dart';
import 'features/profile_stats/data/datasources/profile_stats_local_data_source.dart';
import 'features/profile_stats/data/datasources/profile_stats_remote_data_source.dart';
import 'features/profile_stats/data/repositories/profile_stats_repository_impl.dart';
import 'features/profile_stats/domain/repositories/profile_stats_repository.dart';
import 'features/profile_stats/domain/usecases/get_user_stats_usecase.dart';
import 'features/profile_stats/presentation/cubit/profile_stats_cubit.dart';
import 'firebase_options.dart';
import 'shared/enums/difficulty.dart';
import 'shared/enums/game_type.dart';
import 'shared/enums/player.dart';

GameType _gameTypeFromState(GoRouterState state) {
  final gameParam = state.uri.queryParameters['game'];
  return GameType.values.firstWhere(
    (t) => t.name == gameParam,
    orElse: () => GameType.ticTacToe,
  );
}

Difficulty _difficultyFromState(GoRouterState state) {
  final difficultyParam = state.uri.queryParameters['difficulty'];
  return Difficulty.values.firstWhere(
    (d) => d.name == difficultyParam,
    orElse: () => Difficulty.easy,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation de Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Activation du mode hors ligne Firestore
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Initialisation de SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  // Clean Architecture - Auth
  final AuthLocalDataSource authLocalDataSource = AuthLocalDataSourceImpl(
    sharedPreferences: sharedPreferences,
  );
  final AuthRemoteDataSource authRemoteDataSource = FirebaseAuthDataSourceImpl();
  final AuthRepository authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    localDataSource: authLocalDataSource,
  );

  // Clean Architecture - Profile Stats
  final ProfileStatsLocalDataSource statsLocalDataSource =
      ProfileStatsLocalDataSourceImpl(sharedPreferences: sharedPreferences);
  final ProfileStatsRemoteDataSource statsRemoteDataSource =
      ProfileStatsFirestoreDataSourceImpl();
  final ProfileStatsRepository profileStatsRepository = ProfileStatsRepositoryImpl(
    remoteDataSource: statsRemoteDataSource,
    localDataSource: statsLocalDataSource,
  );

  runApp(
    MainApp(
      authRepository: authRepository,
      profileStatsRepository: profileStatsRepository,
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/stats',
      builder: (context, state) => const StatsScreen(),
    ),
    GoRoute(
      path: '/game-select',
      builder: (context, state) =>
          GameSelectionScreen(gameType: _gameTypeFromState(state)),
    ),
    GoRoute(
      path: '/difficulty',
      builder: (context, state) =>
          DifficultyScreen(gameType: _gameTypeFromState(state)),
    ),
    GoRoute(
      path: '/camp',
      builder: (context, state) => CampSelectionScreen(
        gameType: _gameTypeFromState(state),
        difficulty: _difficultyFromState(state),
      ),
    ),
    GoRoute(
      path: '/game',
      builder: (context, state) {
        final params = state.uri.queryParameters;
        final campParam = params['camp'];
        final camp = Player.values
            .where((p) => p.name == campParam)
            .firstOrNull;
        final gameType = _gameTypeFromState(state);
        final mode = params['mode'] ?? 'twoPlayers';
        final difficulty =
            params.containsKey('difficulty') ? _difficultyFromState(state) : null;

        // Chaque jeu a son écran de partie dédié.
        switch (gameType) {
          case GameType.connect4:
            return Connect4GameScreen(
              gameType: gameType,
              mode: mode,
              difficulty: difficulty,
              camp: camp,
            );
          case GameType.checkers:
            return CheckersGameScreen(
              gameType: gameType,
              mode: mode,
              difficulty: difficulty,
              camp: camp,
            );
          case GameType.ticTacToe:
            return TicTacToeGameScreen(
              gameType: gameType,
              mode: mode,
              difficulty: difficulty,
              camp: camp,
            );
        }
      },
    ),
  ],
);

class MainApp extends StatelessWidget {
  final AuthRepository authRepository;
  final ProfileStatsRepository profileStatsRepository;

  const MainApp({
    super.key,
    required this.authRepository,
    required this.profileStatsRepository,
  });

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<ProfileStatsRepository>.value(
      value: profileStatsRepository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(),
          ),
          BlocProvider<AuthBloc>(
            create: (_) => AuthBloc(
              loginUseCase: LoginUseCase(authRepository),
              registerUseCase: RegisterUseCase(authRepository),
              logoutUseCase: LogoutUseCase(authRepository),
              getCurrentUserUseCase: GetCurrentUserUseCase(authRepository),
              authRepository: authRepository,
            ),
          ),
          BlocProvider<ProfileStatsCubit>(
            create: (_) => ProfileStatsCubit(
              getUserStatsUseCase: GetUserStatsUseCase(profileStatsRepository),
              repository: profileStatsRepository,
            ),
          ),
        ],
        child: BlocBuilder<ThemeCubit, AppThemeType>(
          builder: (context, themeType) {
            return MaterialApp.router(
              title: 'Game Board',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.of(themeType),
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
