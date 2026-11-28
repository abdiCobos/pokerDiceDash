import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poker_dice_dash/models/game_state.dart';
import 'package:poker_dice_dash/providers/game_provider.dart';
import 'package:poker_dice_dash/services/p2p_service.dart';

Future<void> waitFor(bool Function() cond, {String? reason}) async {
  final end = DateTime.now().add(const Duration(seconds: 20));
  while (!cond()) {
    if (DateTime.now().isAfter(end)) fail('timed out: ${reason ?? ''}');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

/// A modified client must not be able to cheat or freeze the host.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      messenger.setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  test('the host ignores host-only messages, fake rebuys and overflowing raises', () async {
    final hostP2p = P2PService();
    final clientP2p = P2PService();
    final host = GameProvider(p2pService: hostP2p)
      ..setHost(true)
      ..setMultiplayer(true)
      ..setGameMode(GameMode.texasHoldem)
      ..setPlayerName('Ana');
    addTearDown(() async {
      host.exitGame();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      host.dispose();
      await clientP2p.dispose();
      await hostP2p.dispose();
    });
    final roster = <Map<String, dynamic>>[];
    clientP2p.onMessageReceived.listen((m) {
      if (m['type'] == 'ROSTER') roster.add(m);
    });
    await hostP2p.startAdvertising('t|1/8|0|0|texasHoldem');
    expect(await clientP2p.connectToHost('127.0.0.1', hostP2p.hostPort!), isTrue);
    final ep = '127.0.0.1:${hostP2p.hostPort}';
    const token = 'luis-secret-token';
    await clientP2p.sendMessage(ep, {'type': 'JOIN_REQUEST', 'playerName': 'Luis', 'password': '', 'token': token, 'endpointId': ep});
    await waitFor(() => host.players.length == 2, reason: 'seated');
    final luis = host.players.firstWhere((p) => !p.isLocal).id;
    host.startMatch();
    await waitFor(() => host.state.status == GameStatus.betting, reason: 'hand dealt');

    // 11: the roster carries seat tokens only as hashes.
    await waitFor(() => roster.isNotEmpty, reason: 'roster received');
    final tokens = Map<String, dynamic>.from(roster.last['tokens'] as Map);
    expect(tokens.values, contains(luis));
    expect(tokens.keys, isNot(contains(token)));

    // 7: a client cannot move the turn (index 99 used to crash the host).
    final turn = host.state.currentPlayerIndex;
    await clientP2p.sendMessage(ep, {'type': 'NEXT_TURN', 'index': 99});
    await clientP2p.sendMessage(ep, {'type': 'NEW_ROUND', 'dealerIndex': 1, 'pot': 999});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(host.state.currentPlayerIndex, turn);

    // 8: no rebuy while holding chips.
    int chips() => host.players.firstWhere((p) => p.id == luis).chipBalance;
    final before = chips();
    await clientP2p.sendMessage(ep, {'type': 'PLAYER_ACTION', 'action': 'REBUY', 'playerId': luis, 'value': 0});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(chips(), before);

    // 9: on Luis's turn, a raise near the int limit is refused instead of wrapping around.
    if (host.players[host.state.currentPlayerIndex].id != luis) host.call(host.localPlayerId);
    await waitFor(() => host.players[host.state.currentPlayerIndex].id == luis && !host.isBetting, reason: "Luis's turn");
    final mine = chips();
    await clientP2p.sendMessage(ep, {'type': 'PLAYER_ACTION', 'action': 'RAISE', 'playerId': luis, 'value': 9223372036854775807});
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(chips(), mine);
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('a peer that sends a huge line with no newline is dropped', () async {
    final hostP2p = P2PService();
    addTearDown(hostP2p.dispose);
    await hostP2p.startAdvertising('t|1/8|0|0|texasHoldem');
    final socket = await Socket.connect('127.0.0.1', hostP2p.hostPort!);
    final closed = socket.drain<void>().then((_) => true, onError: (_) => true);
    socket.add(Uint8List(P2PService.maxLineBytes + 64 * 1024));
    await socket.flush().catchError((_) {});
    expect(await closed.timeout(const Duration(seconds: 10)), isTrue);
    socket.destroy();
  });
}
