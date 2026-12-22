import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../game/game_logic.dart';
import '../theme/app_theme.dart';

/// The grid of guesses. Sizes its tiles to fit the space it is given.
class Board extends StatelessWidget {
  final GameController game;
  final Animation<double> shake;

  const Board({super.key, required this.game, required this.shake});

  @override
  Widget build(BuildContext context) {
    final length = game.wordLength;
    final rows = game.maxAttempts;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 6.0;
        final spare = game.countsOnly ? _countsWidth + gap : 0.0;
        final byWidth =
            (constraints.maxWidth - spare - gap * (length - 1)) / length;
        final byHeight = (constraints.maxHeight - gap * (rows - 1)) / rows;
        final size = math
            .min(66.0, math.min(byWidth, byHeight))
            .floorToDouble();

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int r = 0; r < rows; r++)
                Padding(
                  padding: EdgeInsets.only(bottom: r == rows - 1 ? 0 : gap),
                  child: _buildRow(r, size, gap),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(int r, double size, double gap) {
    final length = game.wordLength;
    final isSubmitted = r < game.guesses.length;
    final isCurrent = r == game.guesses.length && !game.isOver;
    final word = isSubmitted
        ? game.guesses[r]
        : isCurrent
        ? game.input
        : '';
    final isWinningRow =
        game.status == GameStatus.won && r == game.guesses.length - 1;
    // Count-only levels never colour a row, except the winning one
    final states = isSubmitted && (!game.countsOnly || isWinningRow)
        ? scoreGuess(game.guesses[r], game.target)
        : null;

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int c = 0; c < length; c++)
          Padding(
            padding: EdgeInsets.only(right: c == length - 1 ? 0 : gap),
            child: Tile(
              letter: c < word.length ? word[c] : '',
              state: states?[c],
              size: size,
              revealDelay: GameController.revealStep * c,
              // Hinted letters show faintly where the player can still type
              hint: isCurrent && c >= word.length && game.hints.contains(c)
                  ? game.target[c]
                  : null,
              celebrate: isWinningRow,
              celebrateDelay:
                  GameController.revealStep * length +
                  GameController.flipDuration +
                  Duration(milliseconds: 90 * c),
            ),
          ),
        if (game.countsOnly) ...[
          SizedBox(width: gap),
          SizedBox(
            width: _countsWidth,
            child: isSubmitted && !isWinningRow
                ? _RowCounts(
                    counts: guessCounts(game.guesses[r], game.target),
                    size: size,
                  )
                : null,
          ),
        ],
      ],
    );

    // What a screen reader says for the row, e.g. "Guess 1, C correct, ..."
    final String label;
    if (isSubmitted && states != null) {
      final letters = [
        for (int c = 0; c < length; c++)
          '${word[c].toUpperCase()} ${states[c].name}',
      ];
      label = 'Guess ${r + 1}, ${letters.join(', ')}';
    } else if (isSubmitted) {
      final n = guessCounts(game.guesses[r], game.target);
      label =
          'Guess ${r + 1}, ${word.toUpperCase()}, '
          '${n.correct} in place, ${n.present} elsewhere';
    } else if (isCurrent) {
      label = word.isEmpty
          ? 'Row ${r + 1}, empty'
          : 'Row ${r + 1}, typing ${word.toUpperCase()}';
    } else {
      label = 'Row ${r + 1}, empty';
    }

    // Every row keeps the same wrapper so its tiles survive becoming
    // submitted, which is when they flip; only the current row moves.
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: shake,
        builder: (context, child) => Transform.translate(
          offset: Offset(
            isCurrent
                ? math.sin(shake.value * math.pi * 6) * 8 * (1 - shake.value)
                : 0,
            0,
          ),
          child: child,
        ),
        child: row,
      ),
    );
  }
}

const _countsWidth = 40.0;

/// How many letters of a row are right, for count-only levels: green-style
/// count for right place, yellow-style count for right letter, wrong place.
class _RowCounts extends StatelessWidget {
  final ({int correct, int present}) counts;
  final double size;
  const _RowCounts({required this.counts, required this.size});

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    Widget chip(int n, Color color, String label) => Semantics(
      label: '$n $label',
      child: Container(
        width: _countsWidth,
        height: math.min(22, size / 2 - 2),
        margin: const EdgeInsets.symmetric(vertical: 1),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: n > 0 ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Text(
          '$n',
          style: TextStyle(
            color: n > 0 ? colors.onTile : color,
            fontWeight: FontWeight.w900,
            fontSize: 13,
          ),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        chip(counts.correct, colors.correct, 'in the right place'),
        chip(counts.present, colors.present, 'in the word, wrong place'),
      ],
    );
  }
}

/// One letter square. Pops when a letter is typed and flips to show its
/// colour when the guess is submitted.
class Tile extends StatefulWidget {
  final String letter;
  final LetterState? state;
  final double size;
  final Duration revealDelay;
  final String? hint;
  final bool celebrate;
  final Duration celebrateDelay;

  const Tile({
    super.key,
    required this.letter,
    required this.state,
    required this.size,
    this.revealDelay = Duration.zero,
    this.hint,
    this.celebrate = false,
    this.celebrateDelay = Duration.zero,
  });

  @override
  State<Tile> createState() => _TileState();
}

class _TileState extends State<Tile> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
  );
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: GameController.flipDuration,
    // A tile that already has a colour when first built (a restored game)
    // shows it straight away.
    value: widget.state != null ? 1 : 0,
  );
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(Tile old) {
    super.didUpdateWidget(old);
    if (old.letter.isEmpty &&
        widget.letter.isNotEmpty &&
        widget.state == null) {
      _pop.forward(from: 0).then((_) {
        if (mounted) _pop.reverse();
      });
    }
    if (old.state == null && widget.state != null) {
      Future.delayed(widget.revealDelay, () {
        if (mounted) _flip.forward(from: 0);
      });
    }
    if (old.state != null && widget.state == null) _flip.value = 0;
    if (!old.celebrate && widget.celebrate) {
      Future.delayed(widget.celebrateDelay, () {
        if (mounted) _bounce.forward(from: 0);
      });
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _flip.dispose();
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: Listenable.merge([_pop, _flip, _bounce]),
      builder: (context, _) {
        final flipped = _flip.value >= 0.5;
        final angle = _flip.value * math.pi;
        final lift = math.sin(_bounce.value * math.pi) * -widget.size * 0.35;

        Color fill = Colors.transparent;
        Color border = widget.letter.isEmpty
            ? colors.emptyBorder
            : colors.filledBorder;
        Color textColor = scheme.onSurface;
        if (flipped && widget.state != null) {
          fill = switch (widget.state!) {
            LetterState.correct => colors.correct,
            LetterState.present => colors.present,
            LetterState.absent => colors.absent,
          };
          border = fill;
          textColor = colors.onTile;
        }

        final showHint = widget.letter.isEmpty && widget.hint != null;
        return Transform.translate(
          offset: Offset(0, lift),
          child: Transform.scale(
            scale: 1 + _pop.value * 0.1,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.002)
                ..rotateX(flipped ? angle - math.pi : angle),
              child: Container(
                width: widget.size,
                height: widget.size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: fill,
                  gradient: colors.luxe && fill != Colors.transparent
                      ? _sheen(fill)
                      : null,
                  boxShadow:
                      colors.luxe &&
                          flipped &&
                          widget.state == LetterState.correct
                      ? [
                          BoxShadow(
                            color: fill.withValues(alpha: 0.45),
                            blurRadius: 14,
                          ),
                        ]
                      : null,
                  borderRadius: BorderRadius.circular(widget.size * 0.12),
                  border: Border.all(
                    color: showHint
                        ? colors.hint.withValues(alpha: 0.7)
                        : border,
                    width: 2,
                  ),
                ),
                child: Text(
                  (showHint ? widget.hint! : widget.letter).toUpperCase(),
                  style: TextStyle(
                    fontSize: widget.size * 0.5,
                    fontWeight: FontWeight.w800,
                    color: showHint
                        ? colors.hint.withValues(alpha: 0.75)
                        : textColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A metallic highlight across a filled tile, for the premium theme.
LinearGradient _sheen(Color base) => LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color.lerp(base, Colors.white, 0.28)!,
    base,
    Color.lerp(base, Colors.black, 0.25)!,
  ],
  stops: const [0, 0.55, 1],
);
