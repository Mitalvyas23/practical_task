
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:task/post.dart';

/// PostListItem
/// - Accepts a `Post post` and a `Future<void> Function()? onTap` callback.
/// - Picks random remaining time from [10,20,25] in initState.
/// - Starts a Timer.periodic that decrements remaining time each second.
/// - Uses VisibilityDetector to pause/resume the timer:
///     - visibleFraction >= 0.99 -> resume
///     - visibleFraction <= 0.01 -> pause
///     - partial visibility -> pause (per your requirement)
/// - When tapped, pauses timer, awaits `onTap()` (so parent can await Navigator.push),
///   then resumes the timer when the Future completes.
class PostListItem extends StatefulWidget {
  final Post post;

  /// Expect an async callback so the item can `await` navigation and resume after return.
  /// Example:
  ///   onTap: () async {
  ///     _markPostAsRead(post.id);
  ///     await Navigator.push(...);
  ///   }
  final Future<void> Function()? onTap;

  const PostListItem({
    super.key,
    required this.post,
    required this.onTap,
  });

  @override
  State<PostListItem> createState() => _PostListItemState();
}

class _PostListItemState extends State<PostListItem> {
  Timer? _timer;
  late int _remainingTime;

  @override
  void initState() {
    super.initState();
    const options = [10, 20, 25];
    _remainingTime = options[Random().nextInt(options.length)];
    _startTimer();
  }

  void _startTimer() {
    // avoid duplicate timers
    if (_timer != null && _timer!.isActive) return;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingTime > 0) {
        setState(() => _remainingTime--);
      } else {
        // reached zero: cancel timer and update state
        timer.cancel();
        _timer = null;
        if (mounted) setState(() {});
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _resumeTimer() {
    if (_remainingTime > 0 && (_timer == null || !_timer!.isActive)) {
      _startTimer();
    }
  }

  /// Called when user taps item. We pause before calling the parent's async onTap,
  /// await it, then resume after it completes (i.e., after returning from detail).
  Future<void> _handleTap() async {
    _pauseTimer();
    try {
      if (widget.onTap != null) {
        await widget.onTap!();
      }
    } finally {
      // always attempt to resume when the async operation completes
      _resumeTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Unique key per post for correct visibility tracking
    final vKey = Key('visibility_post_${widget.post.id}');

    return VisibilityDetector(
      key: vKey,
      onVisibilityChanged: (info) {
        final vf = info.visibleFraction;
        if (vf >= 0.99) {
          // fully visible
          _resumeTimer();
        } else if (vf <= 0.01) {
          // not visible at all
          _pauseTimer();
        } else {
          // partially visible -> pause (per your requirement)
          _pauseTimer();
        }
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        color: widget.post.isRead ? Colors.white : Colors.yellow[100],

        child: ListTile(
          onTap: _handleTap,
          title: Text(widget.post.title ?? 'Untitled'),
          subtitle: Text(
            _remainingTime > 0 ? 'Time left: $_remainingTime s' : 'Finished',
          ),
          trailing: widget.post.isRead ? Icon(Icons.check) : null
        ),
      ),
    );
  }
}
