import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Animatecount.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/Widgetcustomlayout.dart';

class LikeJumpSvg extends StatefulWidget {
  final String assetPath; // e.g. 'assets/like.svg'
  final double size;
  final double fontsize;
  final String tilte;
  final bool isliked;
  final bool isdark; // icon size in px; default 100
  final bool isposter; // icon size in px; default 100
  final VoidCallback? onLiked; // optional callback

  const LikeJumpSvg({
    super.key,
    required this.assetPath,
    required this.isliked,
    required this.tilte,
    this.isdark = false,
    this.size = 30,
    this.fontsize = 15,
    required this.isposter,
    this.onLiked,
  });

  @override
  State<LikeJumpSvg> createState() => _LikeJumpSvgState();
}

class _LikeJumpSvgState extends State<LikeJumpSvg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  late final Animation<double> _jumpY; // vertical movement (px)
  late final Animation<double> _rotation; // turns (0..1 = full turn)
  late final Animation<double> _scale; // subtle pop

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Jump: 0 → -100px (up) → 0 (down)
    _jumpY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -100.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -100.0, end: 0.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 60,
      ),
    ]).animate(_ctrl);

    // Rotate ~0.75 turns while moving
    _rotation = Tween<double>(begin: 0.0, end: 0.75)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    // Small scale pop
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 65,
      ),
    ]).animate(_ctrl);

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onLiked?.call();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    _ctrl.forward(from: 0); // trigger the jump+rotate animation
  }

  @override
  Widget build(BuildContext context) {
    final int count = int.tryParse(widget.tilte) ?? 0;
    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: widget.isposter
          ? Column(
              // mainAxisAlignment: MainAxisAlignment.center,
              // crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    return Transform.translate(
                      offset: Offset(0, _jumpY.value),
                      child: Transform.rotate(
                        angle: _rotation.value * 5.35 * math.pi,
                        child: Transform.scale(
                          scale: _scale.value,
                          child: SvgPicture.asset(
                            color: widget.isliked
                                ? Color(0xFFFA709A)
                                : widget.isdark
                                    ? Color(0XFFBCBCBC)
                                    : Color(0xFF7E7E7E),
                            widget.assetPath,
                            width: widget.size,
                            height: widget.size,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(
                  width: 5,
                ),
                Container(

                    // alignment: Alignment.bottomCenter,
                    child: Text("Like",
                        style: AppStyle.textStyleBold.copyWith(
                            color: AppColor.colorwhite, fontSize: 15))),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              // crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) {
                    return Transform.translate(
                      offset: Offset(0, _jumpY.value),
                      child: Transform.rotate(
                        angle: _rotation.value * 5.35 * math.pi,
                        child: Transform.scale(
                          scale: _scale.value,
                          child: SvgPicture.asset(
                            color: widget.isliked
                                ? Color(0xFFFA709A)
                                : widget.isdark
                                    ? Color(0XFFBCBCBC)
                                    : Color(0xFF7E7E7E),
                            widget.assetPath,
                            width: widget.size,
                            height: widget.size,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(
                  width: 5,
                ),
                (count < 1000)
                    ? RollingNumber(
                        value: count, // must be int
                        style: GoogleFonts.poppins(
                          fontSize: widget.fontsize,
                          color: AppColor.colorAppHint,
                        ),
                        duration: const Duration(milliseconds: 720),
                        formatWithSeparator: true,
                      )
                    : Text(
                        formatCount(count), // format here
                        style: GoogleFonts.poppins(
                          fontSize: widget.fontsize,
                          color: AppColor.colorAppHint,
                        ),
                      )
              ],
            ),
    );
  }
}

class FeedlikeSvg extends StatefulWidget {
  final String assetPath; // e.g. 'assets/like.svg'
  final double size;
  final double fontsize;
  final String tilte;
  final bool isliked;
  final bool isdark; // icon size in px; default 100
  final bool isposter; // icon size in px; default 100
  final VoidCallback? onLiked; // optional callback

  const FeedlikeSvg({
    super.key,
    required this.assetPath,
    required this.isliked,
    required this.tilte,
    this.size = 30,
    this.isdark = false,
    this.fontsize = 15,
    required this.isposter,
    this.onLiked,
  });

  @override
  State<FeedlikeSvg> createState() => _FeedlikeSvgState();
}

class _FeedlikeSvgState extends State<FeedlikeSvg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  late final Animation<double> _jumpY; // vertical movement (px)
  late final Animation<double> _rotation; // turns (0..1 = full turn)
  late final Animation<double> _scale; // subtle pop

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    // Jump: 0 → -100px (up) → 0 (down)
    _jumpY = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: -100.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: -100.0, end: 0.0)
            .chain(CurveTween(curve: Curves.bounceOut)),
        weight: 60,
      ),
    ]).animate(_ctrl);

    // Rotate ~0.75 turns while moving
    _rotation = Tween<double>(begin: 0.0, end: 0.75)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    // Small scale pop
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 65,
      ),
    ]).animate(_ctrl);

    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onLiked?.call();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    _ctrl.forward(from: 0); // trigger the jump+rotate animation
  }

  @override
  Widget build(BuildContext context) {
    final int count = int.tryParse(widget.tilte) ?? 0;
    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        // mainAxisAlignment: MainAxisAlignment.center,
        // crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) {
              return Transform.translate(
                offset: Offset(0, _jumpY.value),
                child: Transform.rotate(
                  angle: _rotation.value * 5.35 * math.pi,
                  child: Transform.scale(
                    scale: _scale.value,
                    child: SvgPicture.asset(
                      color: widget.isliked
                          ? Color(0xFFFA709A)
                          : widget.isdark
                              ? Color(0XFFBCBCBC)
                              : Color(0xFF7E7E7E),
                      widget.assetPath,
                      width: widget.size,
                      height: widget.size,
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(
            width: 5,
          ),
          (count < 1000)
              ? RollingNumber(
                  value: count, // must be int
                  style: GoogleFonts.poppins(
                    fontSize: widget.fontsize,
                    color: AppColor.colorAppHint,
                  ),
                  duration: const Duration(milliseconds: 720),
                  formatWithSeparator: true,
                )
              : Text(
                  formatCount(count), // format here
                  style: GoogleFonts.poppins(
                    fontSize: widget.fontsize,
                    color: AppColor.colorAppHint,
                  ),
                )
        ],
      ),
    );
  }
}
