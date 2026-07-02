import 'dart:math';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
// import 'package:syncfusion_flutter_gauges/gauges.dart';

class CircularProgressWithDot extends StatelessWidget {
  final double spentMinutes;
  final double totalMinutes;

  const CircularProgressWithDot({
    super.key,
    required this.spentMinutes,
    required this.totalMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final double percent = (spentMinutes / totalMinutes).clamp(0.0, 1.0);
    final double radius = 85;
    final double angle = 2 * pi * percent; // radians

    // Calculate the end point of the arc
    final double dotX = radius + (radius - 6) * cos(angle - pi / 2);
    final double dotY = radius + (radius - 6) * sin(angle - pi / 2);

    return Container(
      height: 210,
      width: 210,
      // margin: EdgeInsets.all(10),
      padding: EdgeInsets.all(21),

      decoration:
          BoxDecoration(color: Color(0xFFD8C4EA), shape: BoxShape.circle),

      child: Container(
        decoration:
            BoxDecoration(color: AppColor.colorwhite, shape: BoxShape.circle),
        child: Stack(
          children: [
            Positioned(
              top: 2,
              right: 3,
              child: CircularPercentIndicator(
                radius: 82,
                lineWidth: 1.0,
                percent: 1.0,
                progressColor: AppColor.colorPrimary,
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ),
            CircularPercentIndicator(
              radius: radius,
              lineWidth: 10.0,
              percent: percent,
              progressColor: AppColor.colorPrimary,
              backgroundColor: Colors.transparent,
              circularStrokeCap: CircularStrokeCap.round,
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Text("${spentMinutes.toInt()}m",
                  //     style:
                  //         TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(spentMinutes.toString(),
                      style: AppStyle.textStyleBold
                          .copyWith(color: AppColor.colorBlack, fontSize: 45)),
                  // Text("of ${totalMinutes.toInt()}m",
                  //     style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
            Positioned(
              left: dotX - 5,
              top: dotY - 5,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Color(0xFFBA68C8),
                  shape: BoxShape.circle,
                  // boxShadow: [
                  //   BoxShadow(
                  //     color: AppColor.colorPrimary.withOpacity(0.5),
                  //     blurRadius: 4,
                  //     spreadRadius: 1,
                  //   )
                  // ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class CircularTimer extends StatelessWidget {
//   final double spentMinutes;
//   final double totalMinutes;

//   const CircularTimer({
//     Key? key,
//     required this.spentMinutes,
//     required this.totalMinutes,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     double percent = (spentMinutes / totalMinutes).clamp(0.0, 1.0);
//     int displayMinutes = spentMinutes.floor();
//     int displaySeconds = ((spentMinutes - displayMinutes) * 60).round();

//     return Container(
//       width: 200,
//       height: 200,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         gradient: LinearGradient(
//           colors: [Colors.purple.shade50, Colors.white],
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//         ),
//       ),
//       child: SfRadialGauge(
//         axes: <RadialAxis>[
//           RadialAxis(
//             startAngle: 270,
//             endAngle: 270 + 360,
//             minimum: 0,
//             maximum: totalMinutes,
//             showTicks: false,
//             showLabels: false,
//             radiusFactor: 0.8,
//             axisLineStyle: AxisLineStyle(
//                 thickness: 0.02,
//                 thicknessUnit: GaugeSizeUnit.factor,
//                 color: AppColor.colorPrimary),
//             pointers: <GaugePointer>[
//               RangePointer(
//                 value: spentMinutes,
//                 width: 0.15,
//                 sizeUnit: GaugeSizeUnit.factor,
//                 color: Colors.deepPurple,
//                 cornerStyle: CornerStyle.bothCurve,
//               ),
//               MarkerPointer(
//                 value: spentMinutes,
//                 markerType: MarkerType.circle,
//                 color: Colors.purpleAccent,
//                 markerWidth: 14,
//                 markerHeight: 14,
//               ),
//             ],
//             annotations: <GaugeAnnotation>[
//               GaugeAnnotation(
//                 positionFactor: 0.1,
//                 angle: 90,
//                 widget: Container(
//                   height: 100,
//                   width: 100,
//                   decoration: BoxDecoration(
//                       color: AppColor.colorwhite, shape: BoxShape.circle),
//                   child: Center(
//                     child: Text(
//                       "${displayMinutes}:${displaySeconds.toString().padLeft(2, '0')}",
//                       style: const TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//               )
//             ],
//           )
//         ],
//       ),
//     );
//   }
// }

// // import 'package:flutter/material.dart';
// // import 'package:makkalcalendar/core/res/AppColor.dart';
// // import 'package:syncfusion_flutter_gauges/gauges.dart';

// // class CustomCircularTimer extends StatelessWidget {
// //   final double spentMinutes;
// //   final double totalMinutes;

// //   const CustomCircularTimer({
// //     Key? key,
// //     required this.spentMinutes,
// //     required this.totalMinutes,
// //   }) : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     double percent = (spentMinutes / totalMinutes).clamp(0.0, 1.0);
// //     int minutes = spentMinutes.floor();
// //     int seconds = ((spentMinutes - minutes) * 60).round();

// //     return Stack(
// //       alignment: Alignment.center,
// //       children: [
// //         // Outer background gradient
// //         Container(
// //           width: 200,
// //           height: 200,
// //           decoration: BoxDecoration(
// //               shape: BoxShape.circle,
// //               color: AppColor.colorPrimary.withOpacity(0.2)
// //               // gradient: LinearGradient(
// //               //   colors: [Colors.purple.shade50, Colors.white],
// //               //   begin: Alignment.topCenter,
// //               //   end: Alignment.bottomCenter,
// //               // ),
// //               ),
// //         ),

// //         // Circular gauge for ring + dot
// //         Container(
// //           height: 200,
// //           width: 200,
// //           padding: EdgeInsets.all(10),
// //           decoration: BoxDecoration(color: AppColor.appbartitlecolor),
// //           child: SfRadialGauge(
// //             backgroundColor: AppColor.colorwhite,
// //             axes: <RadialAxis>[
// //               RadialAxis(
// //                 startAngle: 270,
// //                 endAngle: 270 + 360,
// //                 minimum: 0,
// //                 maximum: totalMinutes,
// //                 showTicks: false,
// //                 showLabels: false,
// //                 radiusFactor: 0.9,
// //                 axisLineStyle: AxisLineStyle(
// //                   thickness: 0.02,
// //                   thicknessUnit: GaugeSizeUnit.factor,
// //                   color: AppColor.colorPrimary,
// //                 ),
// //                 pointers: <GaugePointer>[
// //                   RangePointer(
// //                     value: spentMinutes,
// //                     width: 0.15,
// //                     animationType: AnimationType.ease,
// //                     sizeUnit: GaugeSizeUnit.factor,
// //                     color: AppColor.colorPrimary,
// //                     cornerStyle: CornerStyle.bothCurve,
// //                   ),
// //                   MarkerPointer(
// //                     value: spentMinutes,
// //                     markerType: MarkerType.circle,
// //                     color: AppColor.colorPrimary.withOpacity(0.6),
// //                     markerWidth: 14,
// //                     markerHeight: 14,
// //                   ),
// //                 ],
// //               ),
// //             ],
// //           ),
// //         ),

// //         // Center white circle (overlays everything else)
// //         Container(
// //           width: 170,
// //           height: 170,
// //           decoration: const BoxDecoration(
// //             shape: BoxShape.circle,
// //             // color: Colors.white,
// //           ),
// //           alignment: Alignment.center,
// //           child: Text(
// //             "$minutes:${seconds.toString().padLeft(2, '0')}",
// //             style: const TextStyle(
// //               fontSize: 28,
// //               fontWeight: FontWeight.bold,
// //               color: Colors.black87,
// //             ),
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// class CustomCircularTimer extends StatelessWidget {
//   final double spentMinutes;
//   final double totalMinutes;

//   const CustomCircularTimer({
//     Key? key,
//     required this.spentMinutes,
//     required this.totalMinutes,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     double percent = (spentMinutes / totalMinutes).clamp(0.0, 1.0);
//     int minutes = spentMinutes.floor();
//     int seconds = ((spentMinutes - minutes) * 60).round();

//     return Stack(
//       alignment: Alignment.center,
//       children: [
//         // Outer background gradient
//         Container(
//           width: 200,
//           height: 200,
//           decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: AppColor.colorPrimary.withOpacity(0.2)
//               // gradient: LinearGradient(
//               //   colors: [Colors.purple.shade50, Colors.white],
//               //   begin: Alignment.topCenter,
//               //   end: Alignment.bottomCenter,
//               // ),
//               ),
//         ),

//         // Circular gauge for ring + dot
//         Container(
//           height: 200,
//           width: 200,
//           padding: EdgeInsets.all(10),
//           decoration: BoxDecoration(color: AppColor.appbartitlecolor),
//           child: SfRadialGauge(
//             backgroundColor: AppColor.colorwhite,
//             axes: <RadialAxis>[
//               RadialAxis(
//                 startAngle: 270,
//                 endAngle: 270 + 360,
//                 minimum: 0,
//                 maximum: totalMinutes,
//                 showTicks: false,
//                 showLabels: false,
//                 radiusFactor: 0.9,
//                 axisLineStyle: AxisLineStyle(
//                   thickness: 0.02,
//                   thicknessUnit: GaugeSizeUnit.factor,
//                   color: AppColor.colorPrimary,
//                 ),
//                 pointers: <GaugePointer>[
//                   RangePointer(
//                     value: spentMinutes,
//                     width: 0.15,
//                     animationType: AnimationType.ease,
//                     sizeUnit: GaugeSizeUnit.factor,
//                     color: AppColor.colorPrimary,
//                     cornerStyle: CornerStyle.bothCurve,
//                   ),
//                   MarkerPointer(
//                     value: spentMinutes,
//                     markerType: MarkerType.circle,
//                     color: AppColor.colorPrimary.withOpacity(0.6),
//                     markerWidth: 14,
//                     markerHeight: 14,
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),

//         // Center white circle (overlays everything else)
//         Container(
//           width: 170,
//           height: 170,
//           decoration: const BoxDecoration(
//             shape: BoxShape.circle,
//             // color: Colors.white,
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             "$minutes:${seconds.toString().padLeft(2, '0')}",
//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
