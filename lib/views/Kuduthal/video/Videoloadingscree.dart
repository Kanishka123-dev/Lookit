// import 'package:chewie/chewie.dart';
// import 'package:flutter/material.dart';
// import 'package:makkalcalendar/core/utils/Support.dart';
// import 'package:makkalcalendar/models/news/ResultNews.dart';
// import 'package:video_player/video_player.dart';

// class MakkalVideoPlayer extends StatefulWidget {
//   final ResPost videoUrl;

//   const MakkalVideoPlayer({super.key, required this.videoUrl});

//   @override
//   State<MakkalVideoPlayer> createState() => _MakkalVideoPlayerState();
// }

// class _MakkalVideoPlayerState extends State<MakkalVideoPlayer> {
//   late VideoPlayerController _videoPlayerController;
//   ChewieController? _chewieController;

//   @override
//   void initState() {
//     super.initState();
//     _videoPlayerController =
//         VideoPlayerController.network(widget.videoUrl.youtubeUrl!)
//           ..initialize().then((_) {
//             _chewieController = ChewieController(
//               videoPlayerController: _videoPlayerController,
//               autoPlay: true,
//               looping: false,
//             );
//             setState(() {});
//           });
//   }

//   @override
//   void dispose() {
//     _videoPlayerController.dispose();
//     _chewieController?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: getgredientDecoration(),
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           title: Text("video"),
//         ),
//         body: _chewieController != null &&
//                 _chewieController!.videoPlayerController.value.isInitialized
//             ? Column(
//                 children: [
//                   Container(
//                       height: 200,
//                       child: Chewie(
//                         controller: _chewieController!,
//                       )),
//                   // Title & Meta
//                   Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text("Beautiful Butterfly in Nature",
//                             style: TextStyle(
//                                 fontSize: 18, fontWeight: FontWeight.bold)),
//                         SizedBox(height: 4),
//                         Text("By NatureChannel • Released: July 2025",
//                             style: TextStyle(color: Colors.grey[600])),
//                       ],
//                     ),
//                   ),

//                   // Action Buttons
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         buildActionButton(Icons.thumb_up_alt_outlined, "Like"),
//                         buildActionButton(Icons.comment_outlined, "Comment"),
//                         buildActionButton(Icons.share_outlined, "Share"),
//                       ],
//                     ),
//                   ),

//                   Divider(),

//                   // Comments Section
//                   Padding(
//                     padding: const EdgeInsets.all(12.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text("Comments",
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold)),
//                         SizedBox(height: 8),
//                         Text("- Awesome video! Loved it."),
//                         SizedBox(height: 4),
//                         Text("- Very relaxing visuals."),
//                       ],
//                     ),
//                   ),

//                   Divider(),

//                   // Related Videos Section
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Text("Related Videos",
//                         style: TextStyle(
//                             fontSize: 16, fontWeight: FontWeight.bold)),
//                   ),
//                   SizedBox(height: 8),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Row(
//                       children: List.generate(5, (index) {
//                         return Container(
//                           margin: EdgeInsets.only(right: 12),
//                           width: 120,
//                           height: 80,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(8),
//                             image: DecorationImage(
//                               image: NetworkImage(
//                                   "https://via.placeholder.com/120x80.png?text=Video+${index + 1}"),
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         );
//                       }),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                 ],
//               )
//             : const Center(child: CircularProgressIndicator()),
//       ),
//     );
//   }
// }

// Widget buildActionButton(IconData icon, String label) {
//   return Column(
//     children: [
//       Icon(icon, color: Colors.grey),
//       Text(label, style: TextStyle(fontSize: 12)),
//     ],
//   );
// }
