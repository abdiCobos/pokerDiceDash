import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'app_version.dart';
import 'providers/game_provider.dart';
import 'services/p2p_service.dart';
import 'services/game_settings.dart';
import 'services/logger_service.dart';
import 'l10n/l10n.dart';
import 'ui/screens/lobby_screen.dart';

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Desktop: keep a local log the player can copy from Ajustes into a bug report.
  AppLogger().startFile(appVersion);
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger().error('Flutter: ${details.exceptionAsString()}', details.stack);
  };
  binding.platformDispatcher.onError = (error, stack) {
    AppLogger().error('Uncaught: $error', stack);
    return false; // keep the default handling
  };


  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeRight,
    DeviceOrientation.landscapeLeft,
  ]);
  final p2pService = P2PService();

  await GameSettings().load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider(p2pService: p2pService)),
      ],
      child: const PokerDiceDashApp(),
    ),
  );
}

class PokerDiceDashApp extends StatelessWidget {
  const PokerDiceDashApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilt when the language is changed in Ajustes.
    return ListenableBuilder(listenable: GameSettings(), builder: (context, _) => _app());
  }

  Widget _app() {
    final language = GameSettings().language;
    return MaterialApp(
      title: 'Poker Dice Dash',
      locale: language == AppLanguage.system ? null : Locale(language.name),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeListResolutionCallback: (locales, supported) => resolveLocale(locales?.firstOrNull),
      builder: (context, child) {
        // Texts the network layer shows in Android's "game in progress" notification.
        final t = context.t;
        P2PService.roomOpenNotice = t.notifRoomOpen;
        P2PService.lanActiveNotice = t.notifLanActive;
        return child!;
      },
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        scaffoldBackgroundColor: const Color(0xFF052915),
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: _TableFadeTransitionsBuilder(),
            TargetPlatform.iOS: _TableFadeTransitionsBuilder(),
            TargetPlatform.linux: _TableFadeTransitionsBuilder(),
            TargetPlatform.macOS: _TableFadeTransitionsBuilder(),
            TargetPlatform.windows: _TableFadeTransitionsBuilder(),
          },
        ),
      ),
      home: const LobbyScreen(),
    );
  }
}

/// Screen changes fade in with a slight zoom, like sitting down at the table.
/// The outgoing screen dims a little instead of sliding away.
class _TableFadeTransitionsBuilder extends PageTransitionsBuilder {
  const _TableFadeTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final exit = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOut);
    return FadeTransition(
      opacity: enter,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.94, end: 1).animate(enter),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1, end: 0.6).animate(exit),
          child: child,
        ),
      ),
    );
  }
}
