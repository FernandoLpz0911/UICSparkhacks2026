import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:app/game_rules.dart';

/// A reaction tie-break. When a vote ends level, the tied players each take a
/// turn: wait for the screen to turn green, then tap. The slowest to react is
/// voted out. If the slowest time is shared, nobody goes out.
class TieBreakGame extends StatefulWidget {
  final List<String> tiedPlayers;

  /// Called once the round is settled, with the player voted out, or null when
  /// it stays a tie. The screen also pops with the same value.
  final void Function(String? eliminated)? onResolved;

  const TieBreakGame({super.key, required this.tiedPlayers, this.onResolved});

  @override
  State<TieBreakGame> createState() => _TieBreakGameState();
}

enum _Phase { ready, arming, go, results }

class _TieBreakGameState extends State<TieBreakGame> {
  static const _background = Color.fromARGB(255, 253, 247, 247);
  // Tapping before green counts as the worst possible reaction.
  static const _jumpPenaltyMs = 99999;

  final _rng = Random();
  final _reactionMs = <String, int>{};
  final _stopwatch = Stopwatch();

  Timer? _armTimer;
  int _index = 0;
  _Phase _phase = _Phase.ready;
  String? _tappedEarly;
  String? _eliminated;

  String get _current => widget.tiedPlayers[_index];

  void _onReady() {
    setState(() {
      _phase = _Phase.arming;
      _tappedEarly = null;
    });
    final delay = 800 + _rng.nextInt(2500); // 0.8s to 3.3s
    _armTimer = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      setState(() => _phase = _Phase.go);
      _stopwatch
        ..reset()
        ..start();
    });
  }

  void _onTapArena() {
    if (_phase == _Phase.arming) {
      _armTimer?.cancel();
      _tappedEarly = _current;
      _record(_jumpPenaltyMs);
    } else if (_phase == _Phase.go) {
      _stopwatch.stop();
      _record(_stopwatch.elapsedMilliseconds);
    }
  }

  void _record(int ms) {
    _reactionMs[_current] = ms;
    if (_index + 1 < widget.tiedPlayers.length) {
      setState(() {
        _index++;
        _phase = _Phase.ready;
      });
    } else {
      final out = slowestReaction(_reactionMs);
      setState(() {
        _eliminated = out;
        _phase = _Phase.results;
      });
      widget.onResolved?.call(out);
    }
  }

  @override
  void dispose() {
    _armTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Leaving early would let a tied player skip being voted out.
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _phase == _Phase.go ? Colors.green : _background,
        appBar: AppBar(
          backgroundColor: _background,
          elevation: 0.0,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: const Text(
            'Tie-break',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: (_phase == _Phase.arming || _phase == _Phase.go)
              ? _onTapArena
              : null,
          child: Center(child: _bodyForPhase()),
        ),
      ),
    );
  }

  Widget _bodyForPhase() {
    switch (_phase) {
      case _Phase.ready:
        return _panel(
          lines: [
            'The vote is tied.',
            'Pass the phone to',
            _current,
          ],
          highlight: _current,
          button: _bigButton('Ready', const Color.fromARGB(255, 227, 196, 57),
              _onReady),
        );
      case _Phase.arming:
        return _panel(
          lines: ['Wait for green...', 'then tap as fast as you can'],
        );
      case _Phase.go:
        return _panel(
          lines: ['TAP!'],
          big: true,
        );
      case _Phase.results:
        final out = _eliminated;
        return _panel(
          lines: out == null
              ? ['Still a tie.', 'Nobody goes out.']
              : ['$out lost the tie-break', 'and gets voted out.'],
          highlight: out,
          button: _bigButton(
            'Done',
            const Color.fromARGB(255, 216, 136, 40),
            () => Navigator.of(context).pop(out),
          ),
        );
    }
  }

  Widget _panel({
    required List<String> lines,
    String? highlight,
    Widget? button,
    bool big = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 350,
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black, width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black, offset: Offset(5, 3)),
              ],
            ),
            child: Column(
              children: [
                for (final line in lines)
                  Text(
                    line,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: big
                          ? 48
                          : (line == highlight ? 30 : 22),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
              ],
            ),
          ),
          if (_tappedEarly != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '$_tappedEarly tapped too early.',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          if (button != null) ...[
            const SizedBox(height: 24),
            button,
          ],
        ],
      ),
    );
  }

  Widget _bigButton(String text, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        height: 64,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black, width: 3),
          boxShadow: const [
            BoxShadow(color: Colors.black, offset: Offset(5, 3)),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }
}
