import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';

class SwipeRefreshButton extends StatefulWidget {
  final Future<void> Function() onRefresh;
  final double height;
  final double thumbSize;
  final List<Color> gradientColors;
  final List<Color> fillColors;
  final Color successColor;
  final String label;

  const SwipeRefreshButton({
    super.key,
    required this.onRefresh,
    this.height = 64,
    this.thumbSize = 52,
    this.gradientColors = const [Color(0xFFa78bfa), Color(0xFF22d3ee)],
    this.fillColors = const [Color(0xFFa78bfa), Color(0xFF22d3ee)],
    this.successColor = const Color(0xFF00dcaa),
    this.label = 'Swipe to refresh',
  });

  @override
  State<SwipeRefreshButton> createState() => _SwipeRefreshButtonState();
}

class _SwipeRefreshButtonState extends State<SwipeRefreshButton>
    with SingleTickerProviderStateMixin {
  double _dragX = 0;
  bool _isRefreshing = false;
  bool _isDone = false;

  double _trackWidth = 300;

  late AnimationController _snapController;
  late Animation<double> _snapAnim;

  static const double _pillExtra = 40.0;
  static const double _trackPad = 5.0;
  double get _thumbW => widget.thumbSize + _pillExtra;
  double get _maxDrag => (_trackWidth - _trackPad - _thumbW - _trackPad)
      .clamp(1.0, double.infinity);
  double get _progress => (_dragX / _maxDrag).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_isRefreshing) return;
    setState(() => _dragX = (_dragX + d.delta.dx).clamp(0.0, _maxDrag));
  }

  Future<void> _onDragEnd(DragEndDetails _) async {
    if (_isRefreshing) return;
    if (_progress >= 0.88) {
      setState(() => _isRefreshing = true);
      await widget.onRefresh();
      setState(() => _isDone = true);
      await Future.delayed(const Duration(milliseconds: 700));
    }
    _snapBack();
  }

  void _snapBack() {
    final startX = _dragX;
    _snapAnim = Tween<double>(begin: startX, end: 0).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.elasticOut),
    )..addListener(() {
        setState(() => _dragX = _snapAnim.value.clamp(0.0, _maxDrag));
      });
    _snapController.forward(from: 0).then((_) {
      setState(() {
        _isRefreshing = false;
        _isDone = false;
        _dragX = 0;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.height / 2;

    return LayoutBuilder(
      builder: (_, constraints) {
        _trackWidth = constraints.maxWidth;

        return SizedBox(
          height: widget.height,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(radius),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 1),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withOpacity(0.35),
                      width: 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(radius),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 0,
                          left: 40,
                          right: 40,
                          height: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Colors.transparent,
                                Colors.white.withOpacity(0.35),
                                Colors.transparent,
                              ]),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _progress,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    widget.fillColors[0].withOpacity(0.50),
                                    widget.fillColors[1].withOpacity(0.50),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Center(
                child: AnimatedOpacity(
                  opacity: _isDone ? 0 : (1 - _progress * 2.2).clamp(0, 1),
                  duration: const Duration(milliseconds: 100),
                  child: Align(
                      alignment: Alignment.centerRight,
                      child: _AnimatedArrows(color: Colors.white)),
                ),
              ),
              Center(
                child: AnimatedOpacity(
                  opacity: _isDone ? 1 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: widget.successColor,
                          size: widget.height * 0.30),
                      const SizedBox(width: 6),
                      Text(
                        'Refreshed!',
                        style: TextStyle(
                          color: widget.successColor,
                          fontSize: widget.height * 0.22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: (widget.height - widget.thumbSize) / 2,
                left: _trackPad + _dragX,
                child: GestureDetector(
                  onHorizontalDragUpdate: _onDragUpdate,
                  onHorizontalDragEnd: _onDragEnd,
                  child: _GradientThumb(
                    height: widget.thumbSize,
                    width: _thumbW,
                    gradientColors: widget.gradientColors,
                    isRefreshing: _isRefreshing,
                    progress: _progress,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GradientThumb extends StatefulWidget {
  final double height;
  final double width;
  final List<Color> gradientColors;
  final bool isRefreshing;
  final double progress;

  const _GradientThumb({
    required this.height,
    required this.width,
    required this.gradientColors,
    required this.isRefreshing,
    required this.progress,
  });

  @override
  State<_GradientThumb> createState() => _GradientThumbState();
}

class _GradientThumbState extends State<_GradientThumb>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = widget.height * 0.46;
    return Container(
        width: widget.width,
        height: widget.height,
        padding: EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.height / 2),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.gradientColors[0]
                  .withOpacity(0.35 + widget.progress * 0.3),
              blurRadius: 16 + widget.progress * 10,
              spreadRadius: 1 + widget.progress * 2,
            ),
          ],
        ),
        child: widget.isRefreshing
            ? RotationTransition(
                turns: _spinController,
                child: Icon(Icons.refresh_rounded,
                    color: Colors.white, size: iconSize),
              )
            : Center(
                child: Text(
                  "Get Start",
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w500),
                ),
              ));
  }
}

class _AnimatedArrows extends StatefulWidget {
  final Color color;
  const _AnimatedArrows({required this.color});

  @override
  State<_AnimatedArrows> createState() => _AnimatedArrowsState();
}

class _AnimatedArrowsState extends State<_AnimatedArrows>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final t = ((_controller.value - i * 0.2) % 1.0).clamp(0.0, 1.0);
            final opacity = (t < 0.5 ? t * 2 : (1 - t) * 2).clamp(0.15, 1.0);
            return Opacity(
              opacity: opacity,
              child: Icon(Icons.chevron_right_rounded,
                  color: widget.color.withOpacity(0.85), size: 25),
            );
          },
        );
      }),
    );
  }
}

class GlassToggleButton extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isdark;

  const GlassToggleButton(
      {super.key,
      required this.value,
      required this.onChanged,
      required this.isdark});

  @override
  State<GlassToggleButton> createState() => _GlassToggleButtonState();
}

class _GlassToggleButtonState extends State<GlassToggleButton> {
  late bool isOn;

  @override
  void initState() {
    super.initState();
    isOn = widget.value;
  }

  Future<void> toggle() async {
    setState(() {
      isOn = !isOn;
    });

    widget.onChanged(isOn);

    final box = Hive.box('appBox');

    String selectedLanguage = isOn ? "Tamil" : "English";

    await box.put("Applanguage", selectedLanguage);
    await box.put("isToggle", isOn);

    setState(() {
      Constants.Applanguage = box.get("Applanguage", defaultValue: "English");
    });

    print(Constants.Applanguage);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: toggle,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(45),
          child: GestureDetector(
            onTap: toggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 90,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(45),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.isdark
                      ? [
                          const Color(0xFFFFFFFF).withOpacity(0.45),
                          const Color(0xFFF2E7F8).withOpacity(0.1),
                        ]
                      : [
                          const Color(0xFFCC63F1),
                          const Color(0xFFA020D0),
                        ],
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (
                            // widget.isdark ? Colors.deepPurple :
                            Colors.purple)
                        .withOpacity(0.30),
                    blurRadius: 18,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  /// ACTIVE SWITCH
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeInOut,
                    alignment:
                        isOn ? Alignment.centerRight : Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      width: 45,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: widget.isdark
                              ? [
                                  const Color(0xFFFFFFFF),
                                  const Color(0xFFF2E7F8),
                                ]
                              : [
                                  const Color(0xFF5C006E),
                                  const Color(0xFF7A0E90),
                                ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.18),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (!widget.isdark)
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              "Eng",
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: !widget.isdark
                                    ? Colors.white
                                    : const Color(0xFF8E24AA),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              "தமிழ்",
                              style: GoogleFonts.anekTamil(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: widget.isdark
                                    ? const Color(0xFF8E24AA)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (widget.isdark)
                    Row(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              "Eng",
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isOn
                                    ? Colors.white
                                    : const Color(0xFF8E24AA),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              "தமிழ்",
                              style: GoogleFonts.anekTamil(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isOn
                                    ? const Color(0xFF8E24AA)
                                    : Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ));
  }
}

class SunMoonToggle extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const SunMoonToggle({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  @override
  State<SunMoonToggle> createState() => _SunMoonToggleState();
}

class _SunMoonToggleState extends State<SunMoonToggle>
    with TickerProviderStateMixin {
  late AnimationController _switchCtrl;
  late AnimationController _spinCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _pressCtrl;

  late Animation<double> _sunOpacity;
  late Animation<double> _moonOpacity;
  late Animation<double> _sunScale;
  late Animation<double> _moonScale;
  // late Animation<double> _sunRotateOut;
  // late Animation<double> _moonRotateIn;
  late Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();

    _switchCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      value: widget.isDark ? 1.0 : 0.0,
    );

    // Sun spins slowly and continuously
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Moon gently bobs up and down
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);

    _pressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    _pressScale = Tween<double>(begin: 1.0, end: 0.88)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));

    // Sun fades + shrinks out
    _sunOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _switchCtrl,
        curve: const Interval(0.0, 0.45, curve: Curves.easeIn),
      ),
    );
    _sunScale = Tween<double>(begin: 1.0, end: 0.25).animate(
      CurvedAnimation(
        parent: _switchCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    // Moon pops in with elastic spring
    _moonOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _switchCtrl,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );
    _moonScale = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(
        parent: _switchCtrl,
        curve: const Interval(0.45, 1.0, curve: Curves.elasticOut),
      ),
    );
  }

  @override
  void didUpdateWidget(SunMoonToggle old) {
    super.didUpdateWidget(old);
    if (widget.isDark != old.isDark) {
      widget.isDark ? _switchCtrl.forward() : _switchCtrl.reverse();
    }
  }

  @override
  void dispose() {
    _switchCtrl.dispose();
    _spinCtrl.dispose();
    _floatCtrl.dispose();
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onToggle();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _switchCtrl,
          _spinCtrl,
          _floatCtrl,
          _pressCtrl,
        ]),
        builder: (context, _) {
          return ScaleTransition(
              scale: _pressScale,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  /// FULL CIRCLE BORDER
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 1.5,
                        color: AppColor.colorbordercolor,
                      ),
                    ),
                  ),

                  /// SUN
                  Opacity(
                    opacity: _sunOpacity.value,
                    child: Transform.scale(
                      scale: _sunScale.value,
                      child: Image.asset(
                        'assets/images/moon.png',
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),

                  /// MOON
                  Opacity(
                    opacity: _moonOpacity.value,
                    child: Transform.scale(
                      scale: _moonScale.value,
                      child: Image.asset(
                        'assets/images/sun.png',
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                ],
              ));
        },
      ),
    );
  }
}
