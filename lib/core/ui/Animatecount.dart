import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // add intl: ^0.18.0 (or compatible) to pubspec.yaml if using separators

class RollingNumber extends StatefulWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;
  final bool formatWithSeparator; // true -> show commas "1,234"

  const RollingNumber({
    Key? key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 450),
    this.formatWithSeparator = false,
  }) : super(key: key);

  @override
  _RollingNumberState createState() => _RollingNumberState();
}

class _RollingNumberState extends State<RollingNumber> {
  late int _oldValue;
  late bool _increasing;

  @override
  void initState() {
    super.initState();
    _oldValue = widget.value;
    _increasing = true;
  }

  @override
  void didUpdateWidget(covariant RollingNumber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _oldValue = oldWidget.value;
      _increasing = widget.value >= _oldValue;
    }
  }

  // Returns list of characters (digits and separators) left-to-right
  List<String> _toCharList(int value) {
    final s = widget.formatWithSeparator
        ? NumberFormat.decimalPattern().format(value)
        : value.toString();
    return s.split('');
  }

  // Make both lists same length by left-padding with spaces (so changing length animates nicely)
  List<String> _padLists(List<String> oldList, List<String> newList) {
    final maxLen =
        (oldList.length > newList.length) ? oldList.length : newList.length;
    final paddedOld = List<String>.from(oldList);
    final paddedNew = List<String>.from(newList);
    while (paddedOld.length < maxLen) paddedOld.insert(0, ' ');
    while (paddedNew.length < maxLen) paddedNew.insert(0, ' ');
    return [paddedOld.join(','), paddedNew.join(',')]
        .expand((e) => e.split(','))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final oldChars = _toCharList(_oldValue);
    final newChars = _toCharList(widget.value);

    // pad both so indexes match
    final maxLen =
        oldChars.length > newChars.length ? oldChars.length : newChars.length;
    final paddedOld = List<String>.from(oldChars);
    final paddedNew = List<String>.from(newChars);
    while (paddedOld.length < maxLen) paddedOld.insert(0, ' ');
    while (paddedNew.length < maxLen) paddedNew.insert(0, ' ');

    final textStyle = widget.style ??
        DefaultTextStyle.of(context)
            .style
            .copyWith(fontSize: 20, fontWeight: FontWeight.w600);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxLen, (i) {
        final oldChar = paddedOld[i];
        final newChar = paddedNew[i];

        // If same character (including spaces or separators), don't animate change
        final shouldAnimate = oldChar != newChar;

        // Use digit key to force AnimatedSwitcher to see char changes
        return AnimatedSwitcher(
          duration: widget.duration,
          transitionBuilder: (child, animation) {
            // slide up if increasing, slide down if decreasing
            final offsetAnimation = Tween<Offset>(
              begin: Offset(0, _increasing ? 1.0 : -1.0),
              end: Offset.zero,
            ).animate(animation);

            return ClipRect(
              child: SlideTransition(
                position: offsetAnimation,
                child: child,
              ),
            );
          },
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (currentChild, previousChildren) {
            // keep children horizontal and centered
            return Stack(
              alignment: Alignment.center,
              children: <Widget>[
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          child: Container(
            key: ValueKey<String>(
                newChar + (i.toString())), // unique key per position & char
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            // Show separators (comma) or digits, keep width stable using same style
            child: Text(
              newChar,
              style: textStyle,
            ),
          ),
        );
      }),
    );
  }
}
