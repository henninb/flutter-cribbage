import 'package:material_ui/material_ui.dart';
import '../../game/engine/game_state.dart';
import '../../game/logic/cribbage_scorer.dart';
import '../../game/models/card.dart';
import '../../utils/string_sanitizer.dart';
import 'card_constants.dart';
import 'playing_card_widget.dart';

/// Full-screen hand counting dialog matching Android app
class HandCountingDialog extends StatelessWidget {
  final GameState state;

  const HandCountingDialog({
    super.key,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    // Determine which hand and breakdown to show
    final dialogData = _getDialogData();
    if (dialogData == null) return const SizedBox.shrink();

    return Dialog(
      insetPadding: const EdgeInsets.only(
        top: 8,
        left: 8,
        right: 8,
        bottom: 48,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            // Fixed header
            _buildHeader(context, dialogData.title),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Cards display
                    _buildCardsSection(context, dialogData.hand),
                    const SizedBox(height: 16),

                    // Score breakdown table
                    _buildScoreBreakdown(context, dialogData.breakdown),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _DialogData? _getDialogData() => switch (state.countingPhase) {
        CountingPhase.nonDealer => _DialogData(
            title: state.isPlayerDealer
                ? "${StringSanitizer.possessive(state.opponentName)} Hand"
                : "${StringSanitizer.possessive(state.playerName)} Hand",
            hand: state.isPlayerDealer ? state.opponentHand : state.playerHand,
            breakdown: state.handScores.nonDealerBreakdown,
          ),
        CountingPhase.dealer => _DialogData(
            title: state.isPlayerDealer
                ? "${StringSanitizer.possessive(state.playerName)} Hand"
                : "${StringSanitizer.possessive(state.opponentName)} Hand",
            hand: state.isPlayerDealer ? state.playerHand : state.opponentHand,
            breakdown: state.handScores.dealerBreakdown,
          ),
        CountingPhase.crib => _DialogData(
            title: state.isPlayerDealer
                ? "${StringSanitizer.possessive(state.playerName)} Crib"
                : "${StringSanitizer.possessive(state.opponentName)} Crib",
            hand: state.cribHand,
            breakdown: state.handScores.cribBreakdown,
          ),
        _ => null,
      };

  Widget _buildHeader(BuildContext context, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCardsSection(BuildContext context, List<PlayingCard> hand) {
    final sortedHand = hand.toList()
      ..sort((a, b) {
        final r = a.rank.index.compareTo(b.rank.index);
        return r != 0 ? r : a.suit.index.compareTo(b.suit.index);
      });

    return Column(
      children: [
        // Hand cards
        Column(
          children: [
            Text(
              'Hand',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: CardConstants.playerHandHeight,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(sortedHand.length, (index) {
                    final card = sortedHand[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 0 : 4,
                      ),
                      child: _HandCard(card: card),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildScoreBreakdown(
    BuildContext context,
    DetailedScoreBreakdown? breakdown,
  ) {
    if (breakdown == null || breakdown.entries.isEmpty) {
      return Card(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No points scored',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Card(
      color: Theme.of(context)
          .colorScheme
          .surfaceContainerHighest
          .withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Table header
            Row(
              children: [
                Expanded(
                  flex: 13,
                  child: Text(
                    'Cards',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ),
                Expanded(
                  flex: 10,
                  child: Text(
                    'Type',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  flex: 7,
                  child: Text(
                    'Points',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),

            const Divider(height: 20, thickness: 1),

            // Score entries
            ...breakdown.entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      flex: 13,
                      child: Text(
                        entry.cards.map((c) => c.label).join(' '),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                    Expanded(
                      flex: 10,
                      child: Text(
                        entry.type,
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Expanded(
                      flex: 7,
                      child: Text(
                        '${entry.points}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogData {
  final String title;
  final List<PlayingCard> hand;
  final DetailedScoreBreakdown? breakdown;

  _DialogData({
    required this.title,
    required this.hand,
    this.breakdown,
  });
}

/// Card display for hand counting dialog
class _HandCard extends StatelessWidget {
  final PlayingCard card;

  const _HandCard({required this.card});

  @override
  Widget build(BuildContext context) {
    return PlayingCardWidget(
      card: card,
      width: CardConstants.cardWidth,
      isPlayable: true,
    );
  }
}
