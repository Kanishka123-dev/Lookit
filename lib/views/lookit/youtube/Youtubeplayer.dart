// import 'package:flutter/material.dart';
// import 'package:youtube_player_flutter/youtube_player_flutter.dart';
// import 'package:flutter/services.dart';

// class youtubevideoplayer extends StatefulWidget {
//   /// Accepts either a full YouTube URL (watch?v=, youtu.be, /shorts/...) or just the videoId.
//   final String videoUrlOrId;
//   final String title;

//   const youtubevideoplayer({
//     super.key,
//     required this.videoUrlOrId,
//     this.title = '',
//   });

//   @override
//   State<youtubevideoplayer> createState() => _youtubevideoplayerState();

//   /// Helper to create from URL (for clarity)
//   factory youtubevideoplayer.fromUrl(String url, {String title = ''}) =>
//       youtubevideoplayer(videoUrlOrId: url, title: title);
// }

// class _youtubevideoplayerState extends State<youtubevideoplayer> {
//   late final String _videoId;
//   late YoutubePlayerController _controller;
//   bool isShort = false; // immediate (URL-based) short flag
//   bool isReady = false;
//   Duration _lastDuration = Duration.zero;

//   @override
//   void initState() {
//     super.initState();

//     // Extract id and initial short detection from the URL string
//     _videoId = _extractVideoId(widget.videoUrlOrId);
//     isShort = _detectShortFromUrl(widget.videoUrlOrId);

//     _controller = YoutubePlayerController(
//       initialVideoId: _videoId,
//       flags: const YoutubePlayerFlags(
//         autoPlay: true,
//         mute: false,
//         disableDragSeek: false,
//         enableCaption: true,
//       ),
//     );

//     _controller.addListener(_controllerListener);
//   }

//   void _controllerListener() {
//     final value = _controller.value;

//     // set ready state
//     if (value.isReady != isReady) {
//       setState(() => isReady = value.isReady);
//     }

//     // metadata.duration may start zero then update — only setState on changes
//     final metaDuration = value.metaData.duration;
//     if (metaDuration != null && metaDuration != _lastDuration) {
//       _lastDuration = metaDuration;
//       final shortNow =
//           metaDuration.inSeconds > 0 && metaDuration.inSeconds <= 60;
//       // Only update if it disagrees with the URL-based detection
//       if (shortNow != isShort) {
//         setState(() => isShort = shortNow);
//       }
//     }

//     // Optional: handle errors
//     if (value.hasError) {
//       // Handle error UI if you want:
//       // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Playback error: ${value.errorCode}')));
//     }
//   }

//   @override
//   void dispose() {
//     try {
//       _controller.pause();
//     } catch (_) {}
//     _controller.removeListener(_controllerListener);
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _toggleFullScreen() async {
//     try {
//       await _controller.toggleFullScreenMode;
//     } catch (_) {
//       final isPortraitOnly =
//           MediaQuery.of(context).orientation == Orientation.portrait;
//       if (isPortraitOnly) {
//         await SystemChrome.setPreferredOrientations([
//           DeviceOrientation.landscapeLeft,
//           DeviceOrientation.landscapeRight,
//         ]);
//       } else {
//         await SystemChrome.setPreferredOrientations([
//           DeviceOrientation.portraitUp,
//           DeviceOrientation.portraitDown,
//         ]);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return YoutubePlayerBuilder(
//       player: YoutubePlayer(controller: _controller),
//       builder: (context, player) {
//         return Scaffold(
//           appBar: AppBar(
//             title: Text(widget.title.isEmpty ? 'Video' : widget.title),
//             actions: [
//               IconButton(
//                 tooltip: 'Fullscreen',
//                 icon: const Icon(Icons.fullscreen),
//                 onPressed: _toggleFullScreen,
//               ),
//             ],
//           ),
//           backgroundColor: isShort ? Colors.black : null,
//           body: SingleChildScrollView(
//             child: Column(
//               children: [
//                 const SizedBox(height: 12),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   child: AspectRatio(
//                     aspectRatio: isShort ? (9 / 16) : (16 / 9),
//                     child: Stack(
//                       fit: StackFit.expand,
//                       children: [
//                         player,
//                         if (!isReady)
//                           Container(
//                             color: Colors.black54,
//                             child: const Center(
//                                 child: CircularProgressIndicator()),
//                           ),
//                         Positioned(
//                           right: 8,
//                           bottom: 8,
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 8, vertical: 4),
//                             decoration: BoxDecoration(
//                               color: Colors.black45,
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Text(
//                               isShort
//                                   ? 'Short'
//                                   : (_lastDuration.inSeconds > 0
//                                       ? _formatDuration(_lastDuration)
//                                       : ''),
//                               style: const TextStyle(
//                                   color: Colors.white, fontSize: 12),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 12),
//                   child: Text(
//                     widget.title,
//                     style: const TextStyle(
//                         fontSize: 16, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 // add description, author, share buttons, etc.
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   String _formatDuration(Duration d) {
//     final hoursPart = d.inHours > 0 ? '${d.inHours}:' : '';
//     final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
//     final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
//     return '$hoursPart$minutes:$seconds';
//   }

//   /// Extracts a YouTube videoId from common URL formats or returns the input if it already looks like an id.
//   String _extractVideoId(String input) {
//     final trimmed = input.trim();

//     // If it's already a 11-char id (basic heuristic), return it
//     final idCandidate = RegExp(r'^[a-zA-Z0-9_-]{11}$');
//     if (idCandidate.hasMatch(trimmed)) return trimmed;

//     // common patterns:
//     // https://www.youtube.com/watch?v=VIDEOID
//     // https://youtu.be/VIDEOID
//     // https://www.youtube.com/shorts/VIDEOID
//     try {
//       final uri = Uri.parse(trimmed);
//       // watch?v=
//       if ((uri.host.contains('youtube.com') ||
//               uri.host.contains('www.youtube.com')) &&
//           uri.queryParameters.containsKey('v')) {
//         return uri.queryParameters['v']!;
//       }
//       // youtu.be/ID or youtube.com/shorts/ID or youtube.com/embed/ID
//       final segments = uri.pathSegments;
//       if (segments.isNotEmpty) {
//         // shorts/ID
//         final idx = segments.indexWhere((s) => s == 'shorts' || s == 'embed');
//         if (idx != -1 && segments.length > idx + 1) {
//           return segments[idx + 1];
//         }
//         // youtu.be -> first segment is id
//         if (uri.host.contains('youtu.be')) {
//           return segments.first;
//         }
//         // sometimes direct id in last segment
//         return segments.last;
//       }
//     } catch (_) {
//       // not a valid URI — fall through
//     }

//     // fallback: return the input (best-effort)
//     return trimmed;
//   }

//   /// Quick URL-based detection for Shorts — looks for '/shorts/' or 'shorts?' patterns.
//   bool _detectShortFromUrl(String input) {
//     final low = input.toLowerCase();
//     if (low.contains('/shorts/') ||
//         low.contains('youtube.com/shorts') ||
//         low.contains('shorts?')) {
//       return true;
//     }
//     // If it's a raw id we can't tell — return false and rely on metadata check.
//     return false;
//   }
// }

import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:flutter/services.dart';

class FullWidthYoutubePlayer extends StatefulWidget {
  final String youtubeUrl;

  const FullWidthYoutubePlayer({
    Key? key,
    required this.youtubeUrl,
  }) : super(key: key);

  @override
  State<FullWidthYoutubePlayer> createState() => _FullWidthYoutubePlayerState();
}

class _FullWidthYoutubePlayerState extends State<FullWidthYoutubePlayer> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();

    final videoId = YoutubePlayer.convertUrlToId(widget.youtubeUrl) ?? "";

    _controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        forceHD: true,
      ),
    );

    /// 👇 Listen fullscreen changes
    // _controller.addListener(_fullscreenListener);
  }

  void _fullscreenListener() {
    if (_controller.value.isFullScreen) {
      // ONLY landscape allowed
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      // Back to normal portrait
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_fullscreenListener);
    _controller.dispose();

    // Reset orientation when leaving page
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: _controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.red,
        width: MediaQuery.of(context).size.width,
      ),
      builder: (context, player) {
        return AspectRatio(
          aspectRatio: 16 / 9,
          child: player,
        );
      },
    );
  }
}
