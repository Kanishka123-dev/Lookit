// import 'dart:math';
// import 'package:confetti/confetti.dart';
// import 'package:flutter/material.dart';
// import 'package:makkalcalendar/core/res/AppImage.dart';
// import 'package:scratcher/scratcher.dart'; // ✅ Add this package

// class Scarater extends StatefulWidget {
//   const Scarater({Key? key}) : super(key: key);

//   @override
//   _ScaraterState createState() => _ScaraterState();
// }

// class _ScaraterState extends State<Scarater> {
//   final _confettiController =
//       ConfettiController(duration: Duration(seconds: 1));
//   final _confettiController2 =
//       ConfettiController(duration: Duration(seconds: 1));
//   final _confettiController3 =
//       ConfettiController(duration: Duration(seconds: 1));
//   final _confettiController4 =
//       ConfettiController(duration: Duration(seconds: 1));

//   @override
//   void dispose() {
//     _confettiController.dispose();
//     _confettiController2.dispose();
//     _confettiController3.dispose();
//     _confettiController4.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(primaryColor: Colors.blue, primarySwatch: Colors.blue),
//       home: Scaffold(
//         appBar: AppBar(
//           elevation: 0,
//           title: Text("Scratch card"),
//         ),
//         body: Stack(
//           children: [
//             Align(
//               alignment: Alignment.centerLeft,
//               child: ConfettiWidget(
//                 blastDirection: 0,
//                 confettiController: _confettiController,
//                 blastDirectionality: BlastDirectionality.explosive,
//                 numberOfParticles: 70,
//                 shouldLoop: false,
//                 minimumSize: const Size(5, 5),
//                 maximumSize: const Size(10, 20),
//               ),
//             ),
//             Align(
//               alignment: Alignment.centerRight,
//               child: ConfettiWidget(
//                 blastDirection: pi,
//                 confettiController: _confettiController2,
//                 blastDirectionality: BlastDirectionality.explosive,
//                 numberOfParticles: 70,
//                 shouldLoop: false,
//                 minimumSize: const Size(5, 5),
//                 maximumSize: const Size(10, 20),
//               ),
//             ),
//             Align(
//               alignment: Alignment.bottomCenter,
//               child: ConfettiWidget(
//                 blastDirection: -pi / 2,
//                 confettiController: _confettiController3,
//                 blastDirectionality: BlastDirectionality.explosive,
//                 numberOfParticles: 70,
//                 shouldLoop: false,
//                 minimumSize: const Size(5, 5),
//                 maximumSize: const Size(10, 20),
//               ),
//             ),
//             Align(
//               alignment: Alignment.topCenter,
//               child: ConfettiWidget(
//                 blastDirection: pi / 2,
//                 confettiController: _confettiController4,
//                 blastDirectionality: BlastDirectionality.explosive,
//                 numberOfParticles: 70,
//                 shouldLoop: false,
//                 minimumSize: const Size(5, 5),
//                 maximumSize: const Size(10, 20),
//               ),
//             ),

//             // 🎯 Scratch card area
//             Center(
//               child: Scratcher(
//                 brushSize: 60,
//                 threshold: 75,
//                 image: Image.asset(
//                   AppImage.loookiticon,
//                   fit: BoxFit.cover,
//                 ),
//                 onChange: (value) => print("Scratched: $value%"),
//                 onThreshold: () {
//                   _confettiController.play();
//                   _confettiController2.play();
//                   _confettiController3.play();
//                   _confettiController4.play();
//                 },
//                 child: Container(
//                   height: 200,
//                   width: 200,
//                   alignment: Alignment.center,
//                   color: Colors.amber.shade100,
//                   child: Text(
//                     "🎉 You won 100 Coins!",
//                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
