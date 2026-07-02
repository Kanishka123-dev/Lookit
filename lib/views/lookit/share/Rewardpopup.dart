import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/Providers/RewardProvider.dart';
import 'package:provider/provider.dart';
import 'package:just_audio/just_audio.dart';

class DailyRewardScreen extends StatefulWidget {
  DailyRewardScreen({super.key});

  @override
  State<DailyRewardScreen> createState() => _DailyRewardScreenState();
}

class _DailyRewardScreenState extends State<DailyRewardScreen>
    with TickerProviderStateMixin {
  final player = AudioPlayer();
  final GlobalKey rewardKey = GlobalKey();
  final GlobalKey walletKey = GlobalKey();

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _playCoinSound() async {
    try {
      await player.setAsset('assets/images/lookithome/collect-coins.mp3');
      await player.play();
    } catch (e) {
      print('Error playing coin sound: $e');
    }
  }

  // int totalCoins = 100; // already collected coins
  bool showWallet = false;
  bool playAnimation = false;
  bool showAnimation = false;

  void _onClaimPressed() {
    setState(() {
      showWallet = true;
      playAnimation = true;
    });
  }

  void _startZoomCollectionAnimation(GlobalKey sourceKey, GlobalKey targetKey) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final sourceContext = sourceKey.currentContext;
    final targetContext = targetKey.currentContext;

    // 🔐 Prevent crash if widget not mounted
    if (sourceContext == null || targetContext == null) {
      debugPrint("⚠️ Animation skipped: source/target context is null");
      return;
    }

    final startBox = sourceContext.findRenderObject() as RenderBox;
    final start = startBox.localToGlobal(Offset.zero);

    final endBox = targetContext.findRenderObject() as RenderBox;
    final end = endBox.localToGlobal(Offset.zero);

    AnimationController controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    final flyAnimation = Tween<Offset>(
      begin: start,
      end: end,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

    final scaleAnimation = Tween<double>(begin: 0.5, end: 1.2)
        .chain(CurveTween(curve: Curves.elasticOut))
        .animate(controller);

    OverlayEntry entry = OverlayEntry(
      builder: (context) {
        return AnimatedBuilder(
          animation: controller,
          builder: (_, __) {
            final position = flyAnimation.value;
            final scale = scaleAnimation.value;

            return Positioned(
              left: position.dx,
              top: position.dy,
              child: Transform.scale(
                scale: scale,
                child: Image.asset(
                  'assets/images/lookithome/collect.png',
                  width: 32,
                  height: 32,
                ),
              ),
            );
          },
        );
      },
    );

    overlay.insert(entry);

    controller.forward().then((_) {
      entry.remove();
      controller.dispose();

      setState(() {
        showWallet = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Consumer<RewardProvider>(
        builder: (context, provider, child) {
          final remaining = provider.timeUntilNextClaim;
          final h = remaining.inHours.toString().padLeft(2, '0');
          final m = (remaining.inMinutes % 60).toString().padLeft(2, '0');
          final s = (remaining.inSeconds % 60).toString().padLeft(2, '0');

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image:
                        AssetImage('assets/images/lookithome/rewardback.jpg'),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 30),
                    Column(
                      children: [
                        // First 6 rewards in grid
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: provider.rewards.length > 6
                              ? 6
                              : provider.rewards.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.9,
                          ),
                          itemBuilder: (context, index) {
                            final reward = provider.rewards[index];
                            final isClaimed = index + 1 < provider.currentDay;
                            final isCurrent = index + 1 == provider.currentDay;

                            return InkWell(
                              onTap: provider.isEligible
                                  ? () async {
                                      _onClaimPressed();
                                      provider.claimReward();
                                      _playCoinSound();
                                      _startZoomCollectionAnimation(
                                          rewardKey, walletKey);

                                      Future.delayed(const Duration(seconds: 5),
                                          () {
                                        if (mounted &&
                                            Navigator.canPop(context)) {
                                          Navigator.pop(context);
                                        }
                                      });
                                    }
                                  : null,
                              child: RewardBox(
                                key: isCurrent ? rewardKey : null,
                                day: reward.day,
                                type: reward.type,
                                amount: reward.amount,
                                isClaimed: isClaimed,
                                isCurrent: isCurrent,
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        // 7th day special full-width reward
                        if (provider.rewards.length >= 7)
                          InkWell(
                            onTap: provider.isEligible
                                ? () {
                                    _onClaimPressed();
                                    provider.claimReward();
                                    _playCoinSound();
                                    _startZoomCollectionAnimation(
                                        rewardKey, walletKey);
                                    // ⛔ prevent crash if dialog already closed
                                    Future.delayed(const Duration(seconds: 5),
                                        () {
                                      if (mounted &&
                                          Navigator.canPop(context)) {
                                        Navigator.pop(context);
                                      }
                                    });
                                  }
                                : null,
                            child: SizedBox(
                              width: double.infinity,
                              height: 100, // make it bigger
                              child: RewardBox(
                                key:
                                    provider.currentDay == 7 ? rewardKey : null,
                                day: provider.rewards[6].day,
                                type: provider.rewards[6].type,
                                amount: provider.rewards[6].amount,
                                isClaimed: 7 < provider.currentDay,
                                isCurrent: provider.currentDay == 7,
                                isSeventh: true,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (!provider.isEligible) ...[
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 176, 60, 39),
                            Color.fromARGB(255, 255, 247, 0),
                            Color.fromARGB(255, 179, 255, 0)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(
                            Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                        child: Text(
                          "Next reward in ${h}h ${m}m ${s}s",
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColor.colorwhite),
                        ),
                      ),
                    ]
                  ],
                ),
              ),
              Positioned(
                top: -150,
                left: 13,
                child: InkWell(
                  onTap: () {},
                  child: Image.asset(
                    'assets/images/lookithome/dailyreward.png',
                    height: 200,
                    width: 250,
                  ),
                ),
              ),
              if (showWallet)
                Positioned(
                  key: walletKey,
                  top: -30,
                  left: 0,
                  child: SlideTransitionBox(
                    totalCoins: provider.coins,
                    playAnimation: playAnimation,
                    onAnimationEnd: () {
                      setState(() {
                        playAnimation = false; // stop coin fly after done
                      });
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class RewardBox extends StatelessWidget {
  final int day;
  final String type;
  final int amount;
  final bool isClaimed;
  final bool isCurrent;
  final bool isSeventh;

  const RewardBox({
    super.key,
    required this.day,
    required this.type,
    required this.amount,
    required this.isClaimed,
    required this.isCurrent,
    this.isSeventh = false,
  });

  @override
  Widget build(BuildContext context) {
    double boxHeight = isSeventh ? 100 : 100; // bigger for 7th
    double boxWidth = isSeventh ? 260 : 100;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(2, 2))
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          isClaimed
              ? Image.asset('assets/images/lookithome/claimedreward.png',
                  height: boxHeight, width: boxWidth)
              : isCurrent
                  ? Image.asset(
                      isSeventh
                          ? 'assets/images/lookithome/7threward1.png'
                          : 'assets/images/lookithome/completedreward.png',
                      height: boxHeight,
                      width: boxWidth)
                  : Image.asset(
                      isSeventh
                          ? 'assets/images/lookithome/7threward.png'
                          : 'assets/images/lookithome/nextreward.png',
                      height: boxHeight,
                      width: boxWidth,
                    ),
          // Positioned(
          //     child: Column(
          //   children: [
          //
          //     const SizedBox(height: 6),
          //     Icon(
          //       type == "coins"
          //           ? Icons.monetization_on
          //           : Icons.stars, // Change for boosters
          //       size: isSeventh ? 40 : 28, // 👈 bigger for 7th
          //       color: type == "coins" ? Colors.amber : Colors.blue,
          //     ),
          //     const SizedBox(height: 4),
          //     Text("x$amount",
          //         style: const TextStyle(
          //             fontSize: 16, fontWeight: FontWeight.bold)),
          //     // if (isClaimed)
          //     //   const Icon(Icons.check_circle, color: Colors.green, size: 20),
          //   ],
          // ))

          if (isSeventh == false) ...[
            Positioned(
              // top: 25,
              right: 15,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 252, 76, 0),
                    Color.fromARGB(255, 255, 0, 0),
                    Color.fromARGB(255, 139, 0, 174),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(
                    Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                child: Text(
                  "$amount",
                  style: GoogleFonts.balooThambi2(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 10,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 176, 60, 39),
                    Color.fromARGB(255, 255, 247, 0),
                    Color.fromARGB(255, 179, 255, 0)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(
                    Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                child: Text(
                  "$day",
                  style: GoogleFonts.balooThambi2(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
          if (isSeventh == true) ...[
            Positioned(
              // top: 10,
              bottom: 20,
              left: 110,

              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color.fromARGB(255, 176, 60, 39),
                    Color.fromARGB(255, 255, 247, 0),
                    Color.fromARGB(255, 179, 255, 0)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(
                    Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                child: Text(
                  "$amount",
                  style: GoogleFonts.balooThambi2(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}

// ---------------------------
// Coin Collect Animation
// ---------------------------
class CoinCollectAnimation extends StatefulWidget {
  final VoidCallback onFinish;
  const CoinCollectAnimation({super.key, required this.onFinish});

  @override
  State<CoinCollectAnimation> createState() => _CoinCollectAnimationState();
}

class _CoinCollectAnimationState extends State<CoinCollectAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideIn;
  late Animation<double> _slideOut;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _slideIn = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );

    _slideOut = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1.0, curve: Curves.easeOut),
    );

    _controller.forward().then((_) {
      widget.onFinish();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildCoin(double angle) {
    final double radius = 60;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        double progress = _controller.value;
        double dx = cos(angle) * radius * progress;
        double dy = sin(angle) * radius * progress;
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Opacity(
            opacity: _opacity.value,
            child: Image.asset(
              "assets/images/lookithome/collect.png", // <-- your coin image
              width: 28,
              height: 28,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final slideValue =
            (1 - _slideIn.value) * -150 + _slideOut.value * 150; // slide
        return Positioned(
          top: slideValue,
          left: slideValue,
          child: Opacity(
            opacity: 1 - _opacity.value,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                // color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      offset: const Offset(2, 2)),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _buildCoin(0),
                  _buildCoin(pi / 2),
                  _buildCoin(pi),
                  _buildCoin(3 * pi / 2),
                  // const Icon(Icons.star, size: 40, color: Colors.orange),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class SlideTransitionBox extends StatefulWidget {
  final int totalCoins;
  final bool playAnimation;
  final VoidCallback onAnimationEnd;

  const SlideTransitionBox({
    super.key,
    required this.totalCoins,
    required this.playAnimation,
    required this.onAnimationEnd,
  });

  @override
  State<SlideTransitionBox> createState() => _SlideTransitionBoxState();
}

class _SlideTransitionBoxState extends State<SlideTransitionBox>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _offsetAnimation;
  late AnimationController _coinController;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(-1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _coinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _slideController.forward();

    // Auto-hide after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _slideController.reverse().then((_) {
          if (mounted) {
            // tell parent to hide widget
            widget.onAnimationEnd();
          }
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant SlideTransitionBox oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Play coin animation when triggered
    if (widget.playAnimation && !_coinController.isAnimating) {
      _coinController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _coinController.dispose();
    super.dispose();
  }

  Widget _buildFlyingCoin(double angle) {
    final double radius = 70;
    return AnimatedBuilder(
      animation: _coinController,
      builder: (_, __) {
        double progress = Curves.easeOut.transform(_coinController.value);
        double dx = cos(angle) * radius * (1 - progress);
        double dy = sin(angle) * radius * (1 - progress);
        return Transform.translate(
          offset: Offset(dx, dy),
          child: Opacity(
            opacity: 1 - progress,
            child: Image.asset(
              "assets/images/lookithome/collect.png",
              width: 26,
              height: 26,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: Container(
        width: 130,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.blue.shade400,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on,
                    color: Colors.yellow, size: 28),
                const SizedBox(width: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Text(
                    "${widget.totalCoins}",
                    key: ValueKey<int>(widget.totalCoins),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.playAnimation) ...[
              _buildFlyingCoin(0),
              _buildFlyingCoin(pi / 3),
              _buildFlyingCoin(2 * pi / 3),
              _buildFlyingCoin(pi),
              _buildFlyingCoin(4 * pi / 3),
            ],
          ],
        ),
      ),
    );
  }
}
