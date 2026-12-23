---
name: game-rules
description: Source of truth for the rules of Poker Dice Dash's three modes (Texas Hold'em, Dice Dash, Blackjack) as implemented, plus the known rule bugs. Use before changing game logic in game_provider.dart, blackjack_provider.dart, hand_evaluator.dart or bot code, and when the user asks how a mode works.
---

# Game rules (as implemented, 2026-10-20)

If you change a rule, update this file in the same change. If code and this file disagree,
ask the user which one is intended before "fixing" either.

## Texas Hold'em - `lib/providers/game_provider.dart`
- Everyone starts with 1000. Bots 1-7 (`setBotCount` clamps). Default mode is `diceDash`.
- One fresh shuffled 52-card deck per hand. 2 hole cards each (two passes). All 5 community
  cards are drawn at deal time and revealed via `revealedCommunityCount` (flop 3, turn 1, river 1).
  Burn cards are cosmetic (they do not change the board).
- Blinds SB 10 / BB 20 (or the player's stack if less). Dealer moves to the next active seat
  each hand. 3+ players: SB = after dealer, BB = after SB, UTG acts first preflop.
  Heads-up: dealer is SB.
- Actions: FOLD; CALL/CHECK pays `min(toCall, chips)` (short call = all-in for less);
  RAISE(amount) = call + amount on top, reopens action for everyone not all-in.
  No minimum raise, no cap. UI hides RAISE if calling already means all-in.
- A street ends when every unfolded player has acted (all-ins count as acted). Last player
  standing wins by fold. Post-flop action starts from `smallBlindIndex`.
- Showdown: `HandEvaluator` best 5 of 7, paid with main and side pots (`PotCalculator`).
- Bankruptcy: anyone with 0 chips at a deal is `isBankrupt` (folded, no cards). Bots are then out
  of the game (seat shows "Eliminado"); a human can rebuy to 1000 with RECOMPRAR.
  Seats at 0 are already marked at the end of the hand (`_afterHand`, while 2+ seats have chips),
  so RECOMPRAR shows during the "Siguiente mano" pause; a rebuy then never deals by itself.
- No surprise event (cockfight / raid / roulette) once fewer than 2 seats have chips: the deal
  decides the match first.
- A short all-in big blind is the real bet to match: a small blind that already covers it is not
  asked to act (`_bettingIsOver` compares with the biggest bet on the table, not the nominal 20).
- Next hand: against bots the table waits for "Siguiente mano" (`waitingNextHand`, `nextHand()`),
  so the player can read the showdown; on the LAN it starts 10 s after the end. Tests turn the
  wait off in test/flutter_test_config.dart (`waitForNextHandTap`).

## Dice Dash - same as Texas plus a dice step before EVERY action
- Turn = `GameStatus.diceTurn` (current player rolls 2d6; only the host rolls, clients send
  `ROLL_DICE`; bots roll after 1-2 s) -> `GameStatus.betting` (same player acts) -> next player.
- 1+1 "INTERCAMBIO" (chaos): all live hole cards are pooled, shuffled and redealt 2 each (~2.4 s animation).
- Total 7 "Dados de la suerte": the pot grows by 30% of house money, once per hand.
- Events come from `GameProvider.diceEventFor(a, b)` (`enum DiceEvent`); while one runs,
  `diceEventBusy` blocks bots, the UI and the turn watchdog:
  - Every event waits `diceRollAnimation` (1.25 s) so nothing shows before the dice land.
  - 6+6 "¡ALL-IN!": after 1.4 s the roller raises their whole stack (or calls if they cannot raise).
  - 3+3 "¡ESPÍA!": the roller sees one random hole card of one live opponent (`isCardSpied`;
    unmasked only in that viewer's snapshot; cleared on each deal and on 1+1).
  - 1+6 "¡CARTA EXTRA!": the roller gets a third hole card, shows all three 2.2 s, marks the one that goes (`isDiscardingCard`, fades 0.9 s), keeps the best two (`bestTwoOf`).
  - 2+1 "¡21!" (Blackjack vs dealer) was tried and REMOVED on 2026-10-21: too invasive. Do not re-add.
  - Sum 7 (other than 1+6) = lucky 7 below.

## Pelea de gallos (Dice Dash, cantina scene only) - `lib/models/cock_fight.dart`
- Random event between hands: only when the HOST plays Dice Dash with the Cantina mexicana scene,
  10-15 minutes after the previous one (`_nextCockFightAt`; `--dart-define=COCKFIGHT_SOON=true`
  makes it ~25 s for tests on a device). Never mid-hand, never once the match is over, and only if
  some human has at least 50 chips. No switch in Ajustes (it is part of Dice Dash).
- Two cartoon roosters with boxing gloves (no blood); one is the favourite (pays x1.5, wins 65 %),
  the other pays x3. Bets 50 / 100 / 200 from the table chips, or pass; one bet per fight; a 3 s
  announcement, then 12 s to decide (starts earlier when everyone decided). Bots bet 75 % of the time, 65 % on the favourite.
- Fight 14 s (host timers), then 4.6 s result (the ring leaves the screen from 3.4 s), then the next hand. The winner gets a hug and a cigar
  from a well-dressed hen and leaves with her; the loser gets up and walks off (no harm shown).
- LAN: the host decides; clients see it in the snapshot (`cockFight`) and bet with `COCK_BET`
  (value = chips * 2 + rooster). If the host leaves mid-fight the heir refunds the bets.
- Sprites: `tool/pixelart/gallos.py` -> assets/images/gallos/. Tests: `test/cock_fight_test.dart`.

## La redada (Dice Dash, garito scene only) - `lib/models/police_raid.dart`
- Random event between hands, only when the HOST plays Dice Dash with the Garito clandestino scene,
  10-15 minutes after the previous one (`--dart-define=RAID_SOON=true`: ~25 s, for device tests).
  Everyone at the table with chips is in it; nobody in jail.
- 3.5 s alarm (lights out, red/blue flashes, the lookout shouts), then 12 s to decide in secret:
  bribe 100/200/300, hide, run, snitch on the bosses, or give up. The lookout gives a hint of the
  comandante's mood (his secret price 100-500, +50 per point on your record) and, for a 50 tip,
  tells you if the raid is real (60 %) or a patrol passing by (40 %). `settleRaid` is the rulebook:
  false alarm: bribe wasted, running drops 10 %, giving up costs 20 %; real: enough bribe = free,
  not enough = envelope lost + half of the rest; hide 50/50 lose half; run 60 % escape / 40 %
  lose 30 %; snitch = free + half of what the police took from the others; give up = jail.
- Scapegoat (15 % of real raids, 50 % if a snitch is at the table): the boss blames one human, who
  can pay double the price, accuse him back (coin toss: the boss loses everything) or take the
  blame (jail, +500 at the next table).
- Record: bribe +1, snitch +2 (kept for the table). Snitching: the bots raise on that player for 6
  hands (`isMarked`). Lawyer "Lic. Saúl Buenhombre" (a parody, never the TV character's name):
  once per table gets a jailed player out for half the chips they had.
- Jail (LAN, everyone else jailed): no hand can be dealt, so each `jailWaitPerHand` (20 s) counts as one
  jailed hand; revenge only counts real hands. Clients get `jailLeft` and `favor` so an heir keeps them.
- A seat that joins mid-hand sits folded until the next deal; a seat that leaves and comes back
  (token) is no longer "left" and keeps its chips.
- Jail: alone -> the cell ("Sentencia: 5 años", "5 años después…") and a new table with 1000 each,
  bots keep their memory. LAN -> the seat sits out 2 hands (no RECOMPRAR) and comes back with 1000.
- LAN: clients see the secrets (real, price, others' choices, tips) only at the reveal; actions go
  as `RAID` (value 1xxxx choice*1000+bribe, 20000 tip, 3000x scapegoat, 40000 lawyer).
- Reveal: a real raid shows the outcomes 8.5 s with the next-day paper "EL CHISMOSO" (from 5 s);
  a false alarm shows the outcomes only 5 s and NO paper, so the game goes on quickly.
- Portraits: `tool/pixelart/redada.py` -> assets/images/redada/. Tests: `test/police_raid_test.dart`.

## La ruleta (Dice Dash, casino scene only) - `lib/models/roulette.dart`
- Random event between hands, only when the HOST plays Dice Dash with the Casino de lujo scene,
  10-15 minutes after the previous one (`--dart-define=ROULETTE_SOON=true`: ~25 s for device tests).
- European wheel 0-36. 3 s announcement ("¡Hagan sus apuestas!"), 12 s to bet (starts earlier
  when everyone decided): one bet of 50/100/200 on red, black, even or odd (x2 back) or one number
  (x36 back), or pass. Zero beats every outside bet. Bots bet 80 % of the time (10 % on a number).
- The host draws the number when the wheel starts (7.5 s spin, the ball lands on the drawn pocket),
  4.8 s result, then the next hand. LAN: snapshot `roulette`, bets as `ROULETTE` (value = bet code).
  If the host leaves before the result the bets go back.
- Croupier sprites: `tool/pixelart/crupier.py` -> assets/images/ruleta/. Tests: `test/roulette_test.dart`.

## Hand ranking - `lib/models/hand_evaluator.dart`
High card < pair < two pair < trips < straight < flush < full house < quads < straight flush
< royal flush. A-2-3-4-5 is a 5-high straight. Power = rank<<20 + five 4-bit kickers; equal power = split.

## Blackjack - `lib/providers/blackjack_provider.dart`
- 6-deck shoe (312), replaced by a fresh shoe when < 20 cards remain at a draw.
- Players start with 1000 (auto-rebuy to 1000 at the new round if broke). Bots bet 50-200.
- Payouts (total returned): blackjack 2.5x (3:2), win 2x, 5-Card Charlie 2x (beats dealer 21),
  push 1x, bust 0.
- Dealer draws below 17, stands on every 17 (including soft 17); skips drawing if all players busted.
- Dealer blackjack (natural) ends the round before anyone plays; blackjack vs blackjack = push.
- Insurance (`BlackjackPhase.insurance`): when the dealer's UP card is an ace, before the peek, each
  human who bet and has no blackjack may insure for `bet ~/ 2` (`canInsure`, `takeInsurance`, LAN
  intent `INSURANCE` value 1/0). 8 s (`insuranceTimeout`) then "no". Bots and away seats never insure.
  Dealer blackjack: insurance pays 2:1 (stake x3 back), outcome `SEGURO`; otherwise it is lost and
  the hand goes on. Settled in `_resolveRound` together with the hand. No even money.
- Out of chips: Blackjack refills any seat under 10 (the minimum bet) to 1000 at the next round (humans, bots, LAN).
  Poker: a bot at 0 is out; a human at 0 is `isBankrupt` (sits out, RECOMPRAR
  button sends REBUY). If only ONE seat has chips the match is over: `matchWinnerId` (synced as
  `matchWinner`), status finished, no new hand and no watchdog restart until the host / local
  player taps "Jugar otra vez" (`restartMatch`, everyone to 1000). Clients only see "Salir".
  Against bots the human wins the match when every bot is out.
- 5-Card Charlie: five cards without busting, including a five-card 21 (checked before 21).
- Double: doubles the bet, exactly one card, then stands; never on a hand that already stood. Split: once, identical values only
  (K+Q cannot split), each hand gets one card.
- Bots: basic strategy-lite (hit <= 11; 12-16 hit vs dealer 7-A, 12 also vs 2-3; else stand).

## Rule fixes (2026-10-21) - keep these invariants
- Side pots: showdown pays with `PotCalculator.distribute` (lib/models/pot_calculator.dart):
  one pot per all-in level, folded money stays in, odd chips go left of the dealer, house
  bonus is dead money for the main pot. Never pay "pot / winners".
- All-in run-out: when nobody can bet against anybody (`_bettingIsOver`), the board is dealt
  to showdown without betting (`_runOutBoard`). Also checked right after the deal.
- Post-flop the first to act is the first player LEFT OF THE DEALER who can still bet (SB with
  3+ players, BB heads-up). Blinds seats are stored at the deal (`_sbIndex/_bbIndex`, synced).
- Fold win ends the hand: status `finished`, no current player.
- Raises must be > 0; remote actions are checked for turn AND step (bet vs roll).
- Lucky 7 (Dice Dash): +30% of the pot as HOUSE money (`_houseBonus`), once per hand.
- Rebuy mid-hand: chips now, cards from the next deal.
- Bots wait while the INTERCAMBIO swap is running.
- Blackjack: dealer natural (`isNatural`) ends the round at once; player blackjack vs dealer
  blackjack is a push; double only on the first two cards.
- Tests: `test/pot_calculator_test.dart`, `test/poker_rules_test.dart`,
  `test/blackjack_rules_flow_test.dart` (each one was checked to FAIL on the old code).

## Bots (2026-10-21)
- Poker: `lib/services/poker_bot_ai.dart` (`PokerBotBrain`, pure Dart). Monte Carlo equity vs
  the live opponents (120/260/450 samples for Fácil/Normal/Difícil, easy adds noise), pot odds,
  pot-sized raises in chip units of 10, shoves when committed, bluffs/steals in heads-up or
  3-way pots after the flop. Each seat has a `BotPersonality` (Tiburón, Roca, Calculador,
  Maníaco, Pescador). `_playBotTurn` calls it; bots stop re-raising after 3 raises per street.
- Blackjack: `lib/services/blackjack_bot_ai.dart` (`BlackjackBotBrain`): full multi-deck basic
  strategy (S17, DAS) for Normal/Difícil (Normal deviates ~12% on 12-16), "hit below 15" for Fácil.
- Difficulty is picked in the table setup dialog and saved (`bot_difficulty` pref).
- Tests: `test/poker_bot_ai_test.dart`, `test/blackjack_bot_ai_test.dart`,
  `test/poker_bots_flow_test.dart` (full hands per mode/difficulty), `test/blackjack_bots_test.dart`.
