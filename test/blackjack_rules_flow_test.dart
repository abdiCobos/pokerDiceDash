import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poker_dice_dash/models/blackjack_models.dart';
import 'package:poker_dice_dash/models/card_model.dart';
import 'package:poker_dice_dash/providers/blackjack_provider.dart';

CardModel c(String v, [Suit s = Suit.spades]) => CardModel(value: v, suit: s);

/// One player against the dealer. Deal order: dealer, player, dealer, player.
Future<BlackjackProvider> deal(WidgetTester tester, List<String> dealer, List<String> player, {int bet = 100}) async {
  final bj = BlackjackProvider()..initSinglePlayer(botCount: 0);
  bj.debugStackDeck([c(dealer[0]), c(player[0]), c(dealer[1], Suit.hearts), c(player[1], Suit.hearts)]);
  bj.placeBet('0', bet);
  for (var i = 0; i < 40 && bj.phase == BlackjackPhase.dealing; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 800));
  return bj;
}

Future<void> settle(WidgetTester tester, BlackjackProvider bj) async {
  for (var i = 0; i < 100 && bj.phase != BlackjackPhase.roundEnd; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final ch in ['xyz.luan/audioplayers', 'xyz.luan/audioplayers.global']) {
      messenger.setMockMethodCallHandler(MethodChannel(ch), (call) async => null);
    }
  });

  testWidgets('dealer blackjack ends the round at once and beats a normal hand', (tester) async {
    final bj = await deal(tester, ['A', 'K'], ['9', '7']);
    await settle(tester, bj);
    expect(bj.phase, BlackjackPhase.roundEnd, reason: 'the player must not get a turn against a dealer natural');
    expect(bj.roundNet['0'], -100);
    expect(bj.localPlayer.chipBalance, 900);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('blackjack against dealer blackjack is a push', (tester) async {
    final bj = await deal(tester, ['K', 'A'], ['A', 'Q']);
    await settle(tester, bj);
    expect(bj.roundNet['0'], 0);
    expect(bj.roundOutcome['0'], 'EMPATE');
    expect(bj.localPlayer.chipBalance, 1000);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('player blackjack against a normal dealer hand pays 3:2', (tester) async {
    final bj = await deal(tester, ['9', '7'], ['A', 'K']);
    await settle(tester, bj);
    expect(bj.roundNet['0'], 150);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('double is only allowed on the first two cards', (tester) async {
    final bj = await deal(tester, ['9', '7'], ['2', '3']);
    expect(bj.phase, BlackjackPhase.playerTurn);
    bj.debugStackDeck([c('2', Suit.clubs)]);
    bj.hit('0'); // 2 + 3 + 2 = 7, three cards
    await tester.pump(const Duration(milliseconds: 100));
    final chips = bj.localPlayer.chipBalance;
    bj.doubleDown('0');
    await tester.pump(const Duration(milliseconds: 100));
    expect(bj.localPlayer.chipBalance, chips, reason: 'doubled after hitting');
    expect(bj.localPlayer.hands[0].isDoubledDown, isFalse);
    bj.stand('0');
    await settle(tester, bj);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('a five-card 21 is a 5-Card Charlie and beats the dealer 21', (tester) async {
    final bj = await deal(tester, ['10', '6'], ['2', '3']);
    bj.debugStackDeck([c('4'), c('5'), c('7'), c('5', Suit.clubs)]); // player 21 in five, dealer 21
    for (var i = 0; i < 3; i++) {
      bj.hit('0');
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester, bj);
    expect(bj.localPlayer.hands[0].isCharlie, isTrue);
    expect(bj.roundNet['0'], 100, reason: 'Charlie pays 2x even against 21');
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('no double after standing (the turn moves on a moment later)', (tester) async {
    final bj = await deal(tester, ['9', '7'], ['10', 'K']);
    bj.stand('0');
    bj.doubleDown('0');
    await tester.pump(const Duration(milliseconds: 100));
    expect(bj.localPlayer.hands[0].isDoubledDown, isFalse);
    expect(bj.localPlayer.chipBalance, 900);
    await settle(tester, bj);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('a seat left under the 10-chip minimum is refilled for the next round', (tester) async {
    final bj = await deal(tester, ['A', 'K'], ['9', '7'], bet: 995); // dealer blackjack: 5 chips left
    await settle(tester, bj);
    expect(bj.localPlayer.chipBalance, 5);
    bj.newRound();
    expect(bj.localPlayer.chipBalance, 1000);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('3:2 on an odd bet rounds down (no half chips); no split after standing', (tester) async {
    var bj = await deal(tester, ['9', '7'], ['A', 'K'], bet: 25);
    await settle(tester, bj);
    expect(bj.roundNet['0'], 37);
    await tester.pump(const Duration(seconds: 15));

    bj = await deal(tester, ['9', '7'], ['8', '8']);
    bj.stand('0');
    bj.splitPair('0');
    await tester.pump(const Duration(milliseconds: 100));
    expect(bj.localPlayer.hands.length, 1);
    await settle(tester, bj);
    await tester.pump(const Duration(seconds: 15));
  });

  testWidgets('split, double one hand: each hand is paid on its own bet', (tester) async {
    final bj = await deal(tester, ['10', '6'], ['8', '8']); // dealer 16, player 8+8, bet 100
    // Split: hand 1 gets a 3 (11) and doubles onto a 10 (21); hand 2 gets a 9 (17) and stands.
    // The dealer then draws a 5: 21.
    bj.debugStackDeck([c('3'), c('9'), c('10', Suit.clubs), c('5', Suit.clubs)]);
    bj.splitPair('0');
    await tester.pump(const Duration(milliseconds: 300));
    bj.doubleDown('0');
    await tester.pump(const Duration(milliseconds: 600));
    bj.stand('0');
    await settle(tester, bj);
    final me = bj.localPlayer;
    expect(me.hands.length, 2);
    expect(me.hands[0].betAmount, 200, reason: 'the doubled hand');
    expect(me.hands[1].betAmount, 100);
    // Dealer 21: the doubled 21 pushes (200 back), the 17 loses: net -100.
    expect(bj.roundNet['0'], -100);
    expect(me.chipBalance, 900);
    await tester.pump(const Duration(seconds: 15));
  });
}

