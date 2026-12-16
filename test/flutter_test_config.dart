import 'dart:async';

import 'package:poker_dice_dash/providers/game_provider.dart';

/// Runs before every test file: solo games deal the next hand by themselves (as the app
/// did before the "Siguiente mano" button), so the long flow tests keep moving.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GameProvider.waitForNextHandTap = false;
  await testMain();
}
