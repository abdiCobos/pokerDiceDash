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

  test('a newcomer mid-hand waits for the next deal; a player who comes back keeps the chips', () async {
    GameProvider.turnTimeout = const Duration(seconds: 2);
    addTearDown(() => GameProvider.turnTimeout = const Duration(seconds: 60));
    final hostP2p = P2PService();
    final luisP2p = P2PService();
    final carlaP2p = P2PService();
    final host = GameProvider(p2pService: hostP2p)
      ..setHost(true)
      ..setMultiplayer(true)
      ..setGameMode(GameMode.texasHoldem)
      ..setPlayerName('Ana');
    addTearDown(() async {
      host.exitGame();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      host.dispose();
      await luisP2p.dispose();
      await carlaP2p.dispose();
      await hostP2p.dispose();
    });
    await hostP2p.startAdvertising('t|1/8|0|0|texasHoldem');
    final ep = '127.0.0.1:${hostP2p.hostPort}';
    Future<void> join(P2PService p2p, String name, String token) async {
      expect(await p2p.connectToHost('127.0.0.1', hostP2p.hostPort!), isTrue);
      await p2p.sendMessage(ep, {'type': 'JOIN_REQUEST', 'playerName': name, 'password': '', 'token': token, 'endpointId': ep});
    }

    await join(luisP2p, 'Luis', 'luis-token');
    await waitFor(() => host.players.length == 2, reason: 'Luis seated');
    final luis = host.players.firstWhere((p) => p.name == 'Luis');
    host.startMatch();
    await waitFor(() => host.state.status == GameStatus.betting, reason: 'hand dealt');

    // 1: Carla arrives mid-hand with no cards: she must not be able to win this pot.
    await join(carlaP2p, 'Carla', 'carla-token');
    await waitFor(() => host.players.length == 3, reason: 'Carla seated');
    expect(host.players.firstWhere((p) => p.name == 'Carla').isFolded, isTrue);

    // 2: Luis leaves on purpose and comes straight back: the next deal keeps his chips.
    await luisP2p.sendMessage(ep, {'type': 'LEAVE'});
    await waitFor(() => luis.isAway, reason: 'Luis away');
    await luisP2p.sendMessage(ep, {'type': 'JOIN_REQUEST', 'playerName': 'Luis', 'password': '', 'token': 'luis-token', 'endpointId': ep});
    await waitFor(() => !luis.isAway, reason: 'Luis back');
    final round = host.roundCounter;
    // Ana folds on her turns; Luis's idle turns are played by the turn clock.
    while (host.roundCounter == round) {
      final idx = host.state.currentPlayerIndex;
      if (idx >= 0 && host.players[idx].id == host.localPlayerId && host.state.status == GameStatus.betting && !host.isBetting) {
        host.fold(host.localPlayerId);
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(luis.chipBalance, greaterThan(0));
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('6+6 cannot be dodged by calling over the network; long names are cut; onlookers see nothing', () async {
    final hostP2p = P2PService();
    final luisP2p = P2PService();
    final spyP2p = P2PService();
    final host = GameProvider(p2pService: hostP2p)
      ..setHost(true)
      ..setMultiplayer(true)
      ..setGameMode(GameMode.diceDash)
      ..setPlayerName('Ana');
    addTearDown(() async {
      host.exitGame();
      await Future<void>.delayed(const Duration(milliseconds: 400));
      host.dispose();
      await luisP2p.dispose();
      await spyP2p.dispose();
      await hostP2p.dispose();
    });
    await hostP2p.startAdvertising('t|1/8|0|0|diceDash');
    final ep = '127.0.0.1:${hostP2p.hostPort}';
    // A socket that never gets a seat (say, a wrong password) must not receive the table.
    var spied = 0;
    spyP2p.onMessageReceived.listen((m) {
      if (const {'STATE_UPDATE', 'NEXT_TURN', 'DICE_ROLL', 'NEW_ROUND'}.contains(m['type'])) spied++;
    });
    expect(await spyP2p.connectToHost('127.0.0.1', hostP2p.hostPort!), isTrue);
    expect(await luisP2p.connectToHost('127.0.0.1', hostP2p.hostPort!), isTrue);
    await luisP2p.sendMessage(ep, {'type': 'JOIN_REQUEST', 'playerName': 'L' * 500, 'password': '', 'token': 'luis', 'endpointId': ep});
    await waitFor(() => host.players.length == 2, reason: 'Luis seated');
    final luis = host.players.firstWhere((p) => !p.isLocal);
    expect(luis.name.length, GameProvider.maxNameLength);

    host.startMatch();
    // Ana checks along until it is Luis's turn to roll.
    await waitFor(() {
      final idx = host.state.currentPlayerIndex;
      if (idx < 0) return false;
      final cur = host.players[idx];
      if (cur.id == host.localPlayerId && !host.diceEventBusy && !host.isBetting) {
        if (host.state.status == GameStatus.diceTurn) host.rollDice();
        if (host.state.status == GameStatus.betting) host.call(cur.id);
      }
      return cur.id == luis.id && host.state.status == GameStatus.diceTurn;
    }, reason: "Luis's roll");
    host.debugNextDice = [6, 6];
    await luisP2p.sendMessage(ep, {'type': 'PLAYER_ACTION', 'action': 'ROLL_DICE', 'playerId': luis.id, 'value': 0});
    await waitFor(() => host.state.status == GameStatus.betting, reason: 'rolled');
    // Before the forced all-in lands (1.25 s + 1.4 s), Luis tries a plain call.
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await luisP2p.sendMessage(ep, {'type': 'PLAYER_ACTION', 'action': 'CALL', 'playerId': luis.id, 'value': 0});
    await waitFor(() => luis.chipBalance == 0, reason: 'the 6+6 all-in still happens');
    expect(spied, 0);
  }, timeout: const Timeout(Duration(seconds: 60)));

  test('one token per room: coming back to the same room reclaims the seat', () {
    final g = GameProvider(p2pService: P2PService());
    addTearDown(g.dispose);
    g.useRoomToken('192.168.1.5:47474');
    final first = g.playerToken;
    g.useRoomToken('192.168.1.9:47474');
    expect(g.playerToken, isNot(first), reason: 'another host never sees this token');
    g.useRoomToken('192.168.1.5:47474');
    expect(g.playerToken, first);
  });
}

