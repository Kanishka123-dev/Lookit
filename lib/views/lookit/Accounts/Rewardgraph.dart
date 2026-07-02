import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Providers/RewardProvider.dart';
import 'package:makkalcalendar/Providers/TimetrackProvider.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/ui/Timespendgraph.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Referlist.dart';
import 'package:provider/provider.dart';
// import 'package:syncfusion_flutter_gauges/gauges.dart';

class Rewardgraph extends StatefulWidget {
  const Rewardgraph({Key? key}) : super(key: key);

  @override
  _RewardgraphState createState() => _RewardgraphState();
}

class _RewardgraphState extends State<Rewardgraph>
    with TickerProviderStateMixin {
  // final timetrakker = Provider.of<RewardProvider>(context);
  int coins = 0;
  final GlobalKey _coinTargetKey = GlobalKey();
  final GlobalKey _collectButtonKey = GlobalKey();

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    coins = Provider.of<RewardProvider>(context, listen: false).coins;
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playCoinSound() async {
    try {
      await _audioPlayer.setAsset('assets/images/lookithome/collect-coins.mp3');
      await _audioPlayer.play();
    } catch (e) {
      print('Error playing coin sound: $e');
    }
  }

  void _startZoomCollectionAnimation(GlobalKey sourceKey) {
    final overlay = Overlay.of(context);

    RenderBox startBox =
        sourceKey.currentContext!.findRenderObject() as RenderBox;
    Offset start = startBox.localToGlobal(Offset.zero);

    RenderBox endBox =
        _coinTargetKey.currentContext!.findRenderObject() as RenderBox;
    Offset end = endBox.localToGlobal(Offset.zero);

    AnimationController controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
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
              child: Transform.rotate(
                angle: 180,
                transformHitTests: true,

                // scale: scale,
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

      _playCoinSound(); // 🔊 Play sound when animation completes

      // setState(() {
      //   coins += 1;
      // });
    });
  }

  @override
  Widget build(BuildContext context) {
    final timeTracker = Provider.of<TimeTrackerProvider>(context);
    final reward = Provider.of<RewardProvider>(context);

    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          // backgroundColor: Colors.white,
          title: Text(
            "Reward",
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 16, color: AppColor.colorBlack),
          ),
          leading: IconButton(
            icon: Image.asset(
              AppImage.lookitnavback,
              width: 24,
              height: 24,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          actions: [
            Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Lottie.asset(
                      "assets/images/lookithome/coinwallet.json",
                      key: _coinTargetKey,
                      height: 60,
                      width: 60,
                    ),
                  ),
                  // spacing between icon and text
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        coins.toString(),
                        style: AppStyle.textStyleSemiBold.copyWith(
                          fontSize: 20,
                          color: AppColor.colorBlack,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // actions: [
          //   Container(

          //     child: Row(
          //       mainAxisAlignment: MainAxisAlignment.center,
          //       children: [
          //         Container(
          //           height: 50,
          //           width: 50,
          //           // margin: EdgeInsets.only(right: 10),
          //           decoration: BoxDecoration(
          //             // color: AppColor.colorPrimary,
          //             borderRadius: BorderRadius.circular(25),
          //           ),
          //           child: Lottie.asset(
          //               height: 60,
          //               width: 60,
          //               "assets/images/lookithome/coinwallet.json",
          //               key: _coinTargetKey,
          //               repeat: false),
          //         ),
          //         Container(
          //           height: 50,
          //           width: 50,
          //           margin: EdgeInsets.only(right: 10),
          //           decoration: BoxDecoration(
          //             // color: AppColor.colorPrimary,
          //             borderRadius: BorderRadius.circular(25),
          //           ),
          //           child: Center(
          //             child: Text(
          //               coins.toString(),
          //               style: AppStyle.textStyleSemiBold
          //                   .copyWith(fontSize: 16, color: AppColor.colorBlack),
          //             ),
          //           ),
          //         ),
          //       ],
          //     ),
          //   )
          // ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                child: Center(
                  child: CircularProgressWithDot(
                    spentMinutes: timeTracker.minutes.toDouble(),
                    totalMinutes: 10,
                  ),
                ),
              ),
              SizedBox(
                height: 10,
              ),
              Text(
                "🎯 Goal: Let users read content, track time, and claim a reward if the minimum reading time is met.",
                textAlign: TextAlign.center,
                style: AppStyle.textStyleSemiBold
                    .copyWith(fontSize: 13, color: AppColor.colorBlack),
              ),
              SizedBox(
                height: 10,
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 16),
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: AppColor.colorPrimary,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: AppColor.colorPrimary.withOpacity(0.5),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: timeTracker.isEligible
                          ? GestureDetector(
                              onTap: () {
                                _startZoomCollectionAnimation(
                                    _collectButtonKey);
                                timeTracker.claimTaskReward(reward);
                                setState(() {
                                  coins = reward.coins;
                                });
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: Lottie.asset(
                                      "assets/images/lookithome/coinflip.json",
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    key: _collectButtonKey,
                                    "Claim 10 Coins",
                                    style: AppStyle.textStyleSemiBold.copyWith(
                                      fontSize: 15,
                                      color: AppColor.colorWhite,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.timer,
                                    color: AppColor.colorWhite, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  "Time Spent: ${timeTracker.minutes}m ${timeTracker.seconds}s",
                                  style: AppStyle.textStyleSemiBold.copyWith(
                                    fontSize: 15,
                                    color: AppColor.colorWhite,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColor.colorGraylightscale,
                  border: Border.all(
                    color: AppColor.colorGraydarkscale,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "How It Works?",
                      style: AppStyle.textStyleSemiBold.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStep(
                          icon: "assets/images/lookithome/referral.png",
                          text: "Share the referral link with your friend.",
                        ),
                        SizedBox(
                          height: 25,
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 3),
                            child: CustomPaint(
                              size: Size(0.2, double.infinity),
                              painter: DashedLinePainter(),
                            ),
                          ),
                        ),
                        _buildStep(
                          icon: "assets/images/lookithome/coins.png",
                          text:
                              "After your friend places their first order, you'll 3get 35% off up to ₹400.",
                        ),
                        SizedBox(
                          height: 25,
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 3),
                            child: CustomPaint(
                              size: Size(0.2, double.infinity),
                              painter: DashedLinePainter(),
                            ),
                          ),
                        ),
                        _buildStep(
                          icon: "assets/images/lookithome/money.png",
                          text: "Upon 10 successful referrals, you earn ₹100",
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildStep({required String icon, required String text}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Image.asset(icon, width: 30, height: 30),
      const SizedBox(width: 10),
      Expanded(child: Text(text)),
    ],
  );
}
