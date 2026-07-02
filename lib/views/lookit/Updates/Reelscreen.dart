// import 'package:flutter/material.dart';
// import 'package:makkalcalendar/core/utils/Constants.dart';
// import 'package:video_player/video_player.dart';
// import 'package:visibility_detector/visibility_detector.dart';

// class ReelVideoWidget extends StatefulWidget {
//   final String videoUrl;
//   final String thumbnailUrl;

//   const ReelVideoWidget({
//     super.key,
//     required this.videoUrl,
//     required this.thumbnailUrl,
//   });

//   @override
//   State<ReelVideoWidget> createState() => _ReelVideoWidgetState();
// }

// class _ReelVideoWidgetState extends State<ReelVideoWidget> {
//   VideoPlayerController? _controller;

//   bool isMuted = true;
//   bool isLoading = false;
//   bool showThumbnail = true;
//   bool isPlaying = false;
//   bool isCompleted = false;
//   Duration currentPosition = Duration.zero;
//   Duration totalDuration = Duration.zero;

//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     isMuted = Constants.ismuted;
//   }

//   /// Initialize Video
//   Future<void> _initializeVideo() async {
//     if (_controller != null) return;

//     setState(() {
//       isLoading = true;
//     });

//     _controller = VideoPlayerController.network(widget.videoUrl);

//     await _controller!.initialize();
//     await _controller!.setLooping(false);
//     await _controller!.setVolume(Constants.ismuted ? 0 : 1);

//     _controller!.addListener(() {
//       if (!mounted) return;

//       setState(() {
//         currentPosition = _controller!.value.position;
//         totalDuration = _controller!.value.duration;
//       });

//       if (_controller!.value.position >= _controller!.value.duration &&
//           !_controller!.value.isPlaying) {
//         setState(() {
//           isCompleted = true;
//         });
//       }
//     });

//     setState(() {
//       isLoading = false;
//     });
//   }

//   String formatDuration(Duration duration) {
//     String twoDigits(int n) => n.toString().padLeft(2, '0');

//     final minutes = twoDigits(duration.inMinutes.remainder(60));
//     final seconds = twoDigits(duration.inSeconds.remainder(60));

//     return "$minutes:$seconds";
//   }

//   /// Play Video
//   Future<void> _playVideo() async {
//     await _initializeVideo();

//     await _controller!.play();

//     setState(() {
//       isPlaying = true;
//       showThumbnail = false;
//     });
//   }

//   /// Pause Video
//   void _pauseVideo() {
//     _controller?.pause();
//     setState(() {
//       isPlaying = false;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return VisibilityDetector(
//       key: Key(widget.videoUrl),
//       onVisibilityChanged: (info) {
//         if (info.visibleFraction > 0.7) {
//           _playVideo();
//         } else {
//           _pauseVideo();
//         }
//       },
//       child: Stack(
//         alignment: Alignment.center,
//         children: [
//           /// Thumbnail
//           if (showThumbnail)
//             Image.network(
//               widget.thumbnailUrl,
//               fit: BoxFit.cover,
//               width: double.infinity,
//             ),

//           /// Video Player
//           if (_controller != null && _controller!.value.isInitialized)
//             AnimatedOpacity(
//                 opacity: showThumbnail ? 0 : 1,
//                 duration: const Duration(milliseconds: 300),
//                 child: FittedBox(
//                   fit: BoxFit.cover,
//                   child: SizedBox(
//                     width: _controller!.value.size.width,
//                     height: _controller!.value.size.height,
//                     child: VideoPlayer(_controller!),
//                   ),
//                 )),

//           /// Loading Indicator
//           if (isLoading ||
//               (_controller != null && _controller!.value.isBuffering))
//             const CircularProgressIndicator(),

//           /// Play Button
//           if (!isPlaying && !isLoading)
//             GestureDetector(
//               onTap: _playVideo,
//               child: const Icon(
//                 Icons.play_circle_fill,
//                 size: 80,
//                 color: Colors.white,
//               ),
//             ),

//           if (isCompleted)
//             GestureDetector(
//               onTap: () {
//                 setState(() {
//                   isCompleted = false;
//                 });
//                 _controller!.seekTo(Duration.zero);
//                 _controller!.play();
//               },
//               child: Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: const BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.black54,
//                 ),
//                 child: const Icon(
//                   Icons.replay,
//                   color: Colors.white,
//                   size: 35,
//                 ),
//               ),
//             ),

//           /// Mute Button
//           Positioned(
//             bottom: 10,
//             right: 10,
//             child: GestureDetector(
//               onTap: () {
//                 isMuted = !isMuted;

//                 // update global value
//                 Constants.ismuted = isMuted;

//                 _controller?.setVolume(isMuted ? 0 : 1);

//                 setState(() {});
//               },
//               child: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.black45,
//                   borderRadius: BorderRadius.circular(30),
//                 ),
//                 child: Icon(
//                   Constants.ismuted ? Icons.volume_off : Icons.volume_up,
//                   size: 10,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//           Positioned(
//             left: 0,
//             right: 0,
//             bottom: 0,
//             child: Container(
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 10,
//                 vertical: 6,
//               ),
//               decoration: BoxDecoration(
//                 color: Colors.black.withOpacity(0.35),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   /// Full Width Progress Bar
//                   SizedBox(
//                     height: 3,
//                     width: double.infinity,
//                     child: LinearProgressIndicator(
//                       value: totalDuration.inMilliseconds == 0
//                           ? 0
//                           : currentPosition.inMilliseconds /
//                               totalDuration.inMilliseconds,
//                       backgroundColor: Colors.grey.shade700,
//                       valueColor: const AlwaysStoppedAnimation<Color>(
//                         Colors.red,
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 4),

//                   Row(
//                     children: [
//                       GestureDetector(
//                         onTap: () {
//                           isMuted = !isMuted;

//                           Constants.ismuted = isMuted;

//                           _controller?.setVolume(
//                             isMuted ? 0 : 1,
//                           );

//                           setState(() {});
//                         },
//                         child: Icon(
//                           isMuted ? Icons.volume_off : Icons.volume_up,
//                           size: 16,
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         formatDuration(currentPosition),
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 10,
//                         ),
//                       ),
//                       const Spacer(),
//                       Text(
//                         formatDuration(totalDuration),
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 10,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }
// }

import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class ReelVideoWidget extends StatefulWidget {
  final String videoUrl;
  final String thumbnailUrl;

  const ReelVideoWidget({
    super.key,
    required this.videoUrl,
    required this.thumbnailUrl,
  });

  @override
  State<ReelVideoWidget> createState() => _ReelVideoWidgetState();
}

class _ReelVideoWidgetState extends State<ReelVideoWidget> {
  VideoPlayerController? _controller;

  bool isMuted = true;
  bool isLoading = false;
  bool showThumbnail = true;
  bool isPlaying = false;
  bool isCompleted = false;

  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    isMuted = Constants.ismuted;
  }

  Future<void> _initializeVideo() async {
    if (_controller != null) return;

    setState(() => isLoading = true);

    _controller = VideoPlayerController.network(widget.videoUrl);

    await _controller!.initialize();
    await _controller!.setLooping(false);
    await _controller!.setVolume(isMuted ? 0 : 1);

    _controller!.addListener(_videoListener);

    if (!mounted) return;

    setState(() {
      isLoading = false;
      totalDuration = _controller!.value.duration;
    });
  }

  void _videoListener() {
    if (!mounted || _controller == null) return;

    final value = _controller!.value;

    setState(() {
      currentPosition = value.position;
      totalDuration = value.duration;

      if (value.position >= value.duration &&
          value.duration.inMilliseconds > 0 &&
          !value.isPlaying) {
        isCompleted = true;
        isPlaying = false;
      }
    });
  }

  Future<void> _playVideo() async {
    await _initializeVideo();

    if (_controller == null) return;

    await _controller!.play();

    if (!mounted) return;

    setState(() {
      isPlaying = true;
      isCompleted = false;
      showThumbnail = false;
    });
  }

  Future<void> _replayVideo() async {
    if (_controller == null) return;

    setState(() {
      isCompleted = false; // replay button hide immediately
      isPlaying = true;
      showThumbnail = false;
    });

    await _controller!.seekTo(Duration.zero);
    await _controller!.play();
  }

  void _pauseVideo() {
    _controller?.pause();

    if (!mounted) return;

    setState(() {
      isPlaying = false;
    });
  }

  void _toggleMute() {
    isMuted = !isMuted;
    Constants.ismuted = isMuted;

    _controller?.setVolume(isMuted ? 0 : 1);

    setState(() {});
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
  }

  double get progressValue {
    if (totalDuration.inMilliseconds <= 0) return 0;
    return (currentPosition.inMilliseconds / totalDuration.inMilliseconds)
        .clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.videoUrl),
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.7) {
          _playVideo();
        } else {
          _pauseVideo();
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showThumbnail)
              Positioned.fill(
                child: Image.network(
                  widget.thumbnailUrl,
                  fit: BoxFit.cover,
                ),
              ),
            if (_controller != null && _controller!.value.isInitialized)
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: showThumbnail ? 0 : 1,
                  duration: const Duration(milliseconds: 300),
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller!.value.size.width,
                      height: _controller!.value.size.height,
                      child: VideoPlayer(_controller!),
                    ),
                  ),
                ),
              ),
            if (isLoading ||
                (_controller != null && _controller!.value.isBuffering))
              const CircularProgressIndicator(),
            if (!isPlaying && !isLoading && !isCompleted)
              GestureDetector(
                onTap: _playVideo,
                child: const Icon(
                  Icons.play_circle_fill,
                  size: 70,
                  color: Colors.white,
                ),
              ),
            if (isCompleted)
              GestureDetector(
                onTap: _replayVideo,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black54,
                  ),
                  child: const Icon(
                    Icons.replay,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.black.withOpacity(0.35),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 3,
                      width: double.infinity,
                      child: LinearProgressIndicator(
                        value: progressValue,
                        backgroundColor: Colors.grey.shade700,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(Colors.red),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _toggleMute,
                            child: Icon(
                              isMuted ? Icons.volume_off : Icons.volume_up,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatDuration(currentPosition),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatDuration(totalDuration),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    super.dispose();
  }
}
