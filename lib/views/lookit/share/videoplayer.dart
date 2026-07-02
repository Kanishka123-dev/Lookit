import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:wechat_camera_picker/wechat_camera_picker.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:video_thumbnail/video_thumbnail.dart' as vt;
// then you'd need vt.ImageFormat.JPEG

// class CustomSquareVideoPlayer extends StatefulWidget {
//   final String? videoUrl;
//   final File? videoFile;
//   final bool autoPlay;
//   final double size;

//   const CustomSquareVideoPlayer({
//     super.key,
//     this.videoUrl,
//     this.videoFile,
//     this.autoPlay = false,
//     this.size = 300,
//   });

//   @override
//   State<CustomSquareVideoPlayer> createState() =>
//       _CustomSquareVideoPlayerState();
// }

// class _CustomSquareVideoPlayerState extends State<CustomSquareVideoPlayer> {
//   late VideoPlayerController controller;
//   bool wasPlayingBeforeHidden = false;

//   @override
//   void initState() {
//     super.initState();

//     if (widget.videoFile != null) {
//       controller = VideoPlayerController.file(widget.videoFile!);
//     } else {
//       controller = VideoPlayerController.networkUrl(
//         Uri.parse(widget.videoUrl!),
//       );
//     }

//     controller.initialize().then((_) {
//       if (!mounted) return;
//       if (widget.autoPlay) controller.play();
//       setState(() {});
//     });

//     controller.addListener(() {
//       if (mounted) setState(() {});
//     });
//   }

//   void playPause() {
//     controller.value.isPlaying ? controller.pause() : controller.play();
//   }

//   @override
//   void dispose() {
//     controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!controller.value.isInitialized) {
//       return Container(
//         height: widget.size,
//         width: widget.size,
//         color: Colors.black,
//         child: const Center(child: CircularProgressIndicator()),
//       );
//     }

//     final position = controller.value.position;
//     final duration = controller.value.duration;

//     return VisibilityDetector(
//       key: Key(widget.videoFile?.path ?? widget.videoUrl ?? 'video'),
//       onVisibilityChanged: (info) {
//         final visiblePercentage = info.visibleFraction * 100;

//         if (visiblePercentage < 80) {
//           if (controller.value.isPlaying) {
//             wasPlayingBeforeHidden = true;
//             controller.pause();
//           }
//         } else {
//           if (widget.autoPlay && wasPlayingBeforeHidden) {
//             controller.play();
//           }
//         }
//       },
//       child: SizedBox(
//         width: widget.size,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               height: widget.size,
//               width: widget.size,
//               decoration: BoxDecoration(
//                 color: Colors.black,
//                 borderRadius: BorderRadius.circular(15),
//                 border: Border.all(
//                   width: 1,
//                   color: AppColor.colorbordercolor,
//                 ),
//               ),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(15),
//                 child: Stack(
//                   alignment: Alignment.center,
//                   children: [
//                     Center(
//                       child: AspectRatio(
//                         aspectRatio: controller.value.aspectRatio,
//                         child: VideoPlayer(controller),
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: playPause,
//                       child: Container(
//                         height: widget.size,
//                         width: widget.size,
//                         color: Colors.transparent,
//                         child: Center(
//                           child: controller.value.isPlaying
//                               ? const SizedBox()
//                               : Container(
//                                   height: 60,
//                                   width: 60,
//                                   decoration: const BoxDecoration(
//                                     color: Colors.black54,
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: const Icon(
//                                     Icons.play_arrow,
//                                     color: Colors.white,
//                                     size: 38,
//                                   ),
//                                 ),
//                         ),
//                       ),
//                     ),
//                     Positioned(
//                       left: 0,
//                       right: 0,
//                       bottom: 0,
//                       child: SliderTheme(
//                         data: SliderTheme.of(context).copyWith(
//                           trackHeight: 2,
//                           thumbShape: const RoundSliderThumbShape(
//                             enabledThumbRadius: 0,
//                           ),
//                           overlayShape: SliderComponentShape.noOverlay,
//                           activeTrackColor: Colors.red,
//                           inactiveTrackColor: Colors.grey,
//                         ),
//                         child: Slider(
//                           min: 0,
//                           max: duration.inMilliseconds.toDouble(),
//                           value: position.inMilliseconds
//                               .clamp(0, duration.inMilliseconds)
//                               .toDouble(),
//                           onChanged: (value) {
//                             controller.seekTo(
//                               Duration(milliseconds: value.toInt()),
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

class CustomSquareVideoPlayer extends StatefulWidget {
  final String? videoUrl;
  final BuildContext? context;
  final File? videoFile;
  final String? thumbnailUrl; // ← new
  final File? thumbnailFile; // ← new
  final bool autoPlay;
  final double size;

  const CustomSquareVideoPlayer({
    super.key,
    this.videoUrl,
    this.videoFile,
    this.context,
    this.thumbnailUrl,
    this.thumbnailFile,
    this.autoPlay = false,
    this.size = 300,
  });

  @override
  State<CustomSquareVideoPlayer> createState() =>
      _CustomSquareVideoPlayerState();
}

class _CustomSquareVideoPlayerState extends State<CustomSquareVideoPlayer> {
  late VideoPlayerController controller;
  bool wasPlayingBeforeHidden = false;
  bool _thumbnailVisible = true; // ← new

  @override
  void initState() {
    super.initState();

    if (widget.videoFile != null) {
      controller = VideoPlayerController.file(widget.videoFile!);
    } else {
      controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl!),
      );
    }

    controller.initialize().then((_) {
      if (!mounted) return;
      if (widget.autoPlay) {
        controller.play();
        setState(() => _thumbnailVisible = false); // ← hide on autoplay
      }
      setState(() {});
    });

    controller.addListener(() {
      if (!mounted) return;
      // Hide thumbnail as soon as video starts playing
      if (controller.value.isPlaying && _thumbnailVisible) {
        setState(() => _thumbnailVisible = false);
      }
      setState(() {});
    });
  }

  void playPause() {
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      setState(() => _thumbnailVisible = false); // ← hide on manual play too
      controller.play();
    }
  }

  /// Builds the thumbnail widget based on what was provided
  Widget _buildThumbnail() {
    if (widget.thumbnailFile != null) {
      return Image.file(
        widget.thumbnailFile!,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
      );
    } else if (widget.thumbnailUrl != null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            width: 1,
            color: AppColor.colorbordercolor,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Image.network(
            widget.thumbnailUrl!,
            width: MediaQuery.of(context).size.width * 0.90,
            height: MediaQuery.of(context).size.width * 0.90,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white54),
                ),
              );
            },
            errorBuilder: (_, __, ___) => Container(color: Colors.black),
          ),
        ),
      );
    }
    // No thumbnail provided — show plain black
    return Container(color: Colors.black);
  }

  bool get _hasThumbnail =>
      widget.thumbnailUrl != null || widget.thumbnailFile != null;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!controller.value.isInitialized) {
      return Container(
        width: MediaQuery.of(context).size.width * 0.90,
        height: MediaQuery.of(context).size.width * 0.90,
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Show thumbnail during initial buffering if available
            if (_hasThumbnail)
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: _buildThumbnail(),
              ),
            if (!_hasThumbnail) const CircularProgressIndicator(),
            // Play button overlay over thumbnail while loading
            if (_hasThumbnail)
              Container(
                width: MediaQuery.of(context).size.width * 0.90,
                height: MediaQuery.of(context).size.width * 0.90,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    width: 1,
                    color: AppColor.colorbordercolor,
                  ),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      color: Colors.white70,
                      strokeWidth: 3,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final position = controller.value.position;
    final duration = controller.value.duration;

    return VisibilityDetector(
      key: Key(widget.videoFile?.path ?? widget.videoUrl ?? 'video'),
      onVisibilityChanged: (info) {
        final visiblePercentage = info.visibleFraction * 100;
        if (visiblePercentage < 80) {
          if (controller.value.isPlaying) {
            wasPlayingBeforeHidden = true;
            controller.pause();
          }
        } else {
          if (widget.autoPlay && wasPlayingBeforeHidden) {
            controller.play();
          }
        }
      },
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.90,
        height: MediaQuery.of(context).size.width * 0.90,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: MediaQuery.of(context).size.width * 0.90,
              height: MediaQuery.of(context).size.width * 0.90,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  width: 1,
                  color: AppColor.colorbordercolor,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Video layer
                    Center(
                      child: AspectRatio(
                        aspectRatio: controller.value.aspectRatio,
                        child: VideoPlayer(controller),
                      ),
                    ),

                    // ── Thumbnail overlay (fades out on play) ──
                    if (_hasThumbnail)
                      AnimatedOpacity(
                        opacity: _thumbnailVisible ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: _buildThumbnail(),
                      ),

                    // Tap to play/pause
                    GestureDetector(
                      onTap: playPause,
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.90,
                        height: MediaQuery.of(context).size.width * 0.90,
                        color: Colors.transparent,
                        child: Center(
                          child: controller.value.isPlaying
                              ? const SizedBox()
                              : Container(
                                  height: 60,
                                  width: 60,
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow,
                                    color: Colors.white,
                                    size: 38,
                                  ),
                                ),
                        ),
                      ),
                    ),

                    // Progress slider
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 0,
                          ),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: Colors.red,
                          inactiveTrackColor: Colors.grey,
                        ),
                        child: Slider(
                          min: 0,
                          max: duration.inMilliseconds.toDouble(),
                          value: position.inMilliseconds
                              .clamp(0, duration.inMilliseconds)
                              .toDouble(),
                          onChanged: (value) {
                            controller.seekTo(
                              Duration(milliseconds: value.toInt()),
                            );
                          },
                        ),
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
}

class VideoThumbnailTimeline extends StatefulWidget {
  final File videoFile;
  final Color boxcolor;
  final Color bordercolor;
  final Function(File thumbnail, Duration position) onThumbnailSelected;

  const VideoThumbnailTimeline({
    super.key,
    required this.videoFile,
    required this.onThumbnailSelected,
    required this.boxcolor,
    required this.bordercolor,
  });

  @override
  State<VideoThumbnailTimeline> createState() => _VideoThumbnailTimelineState();
}

class _VideoThumbnailTimelineState extends State<VideoThumbnailTimeline> {
  late VideoPlayerController controller;

  List<File> thumbnails = [];
  double sliderValue = 0.0;
  bool isLoading = true;
  bool isGeneratingSelectedThumb = false;

  @override
  void initState() {
    super.initState();
    initVideo();
  }

  Future<void> generateTimelineThumbnails() async {
    final dir = await getTemporaryDirectory();
    final duration = controller.value.duration;
    thumbnails.clear();

    final int totalSeconds = duration.inSeconds;
    final int interval = 3;
    final int count = (totalSeconds / interval).ceil();

    for (int i = 0; i < count; i++) {
      final timeMs = i * interval * 1000;

      // Each thumbnail gets its own unique directory → forces unique filename
      final uniqueDir = Directory(
        '${dir.path}/thumb_${widget.videoFile.hashCode}_$i',
      );
      if (!await uniqueDir.exists()) {
        await uniqueDir.create(recursive: true);
      }

      try {
        final path = await VideoThumbnail.thumbnailFile(
          video: widget.videoFile.path,
          thumbnailPath: uniqueDir.path,
          imageFormat: vt.ImageFormat.JPEG, // ← add JPEG
          timeMs: timeMs,
          quality: 80,
        );

        if (path != null && mounted) {
          thumbnails.add(File(path));
          setState(() {});
        }
      } catch (e) {
        debugPrint('Timeline thumb $i error: $e');
      }
    }
  }

  Future<void> selectThumbnail(double value) async {
    final requestId = ++_currentThumbRequestId;

    final dir = await getTemporaryDirectory();
    final duration = controller.value.duration;
    final int timeMs = (duration.inMilliseconds * value).toInt();

    // Unique dir per timeMs position
    final uniqueDir = Directory(
      '${dir.path}/sel_${widget.videoFile.hashCode}_$timeMs',
    );
    if (!await uniqueDir.exists()) {
      await uniqueDir.create(recursive: true);
    }

    try {
      final path = await VideoThumbnail.thumbnailFile(
        video: widget.videoFile.path,
        thumbnailPath: uniqueDir.path,
        imageFormat: vt.ImageFormat.JPEG,
        timeMs: timeMs,
        quality: 95,
      );

      if (requestId != _currentThumbRequestId) return;

      if (path != null && mounted) {
        widget.onThumbnailSelected(
          File(path),
          Duration(milliseconds: timeMs),
        );
      }
    } catch (e) {
      debugPrint('Select thumb error: $e');
    }
  }

  Future<void> initVideo() async {
    controller = VideoPlayerController.file(widget.videoFile);
    await controller.initialize();
    await generateTimelineThumbnails();

    if (!mounted) return;

    setState(() => isLoading = false);

    await Future.delayed(const Duration(milliseconds: 100));

    if (mounted) await selectThumbnail(0.0);
  }

  int _currentThumbRequestId = 0;

  Timer? _debounceTimer;

  void updateDragPosition(double dx, double width) {
    double value = dx / width;
    value = value.clamp(0.0, 1.0);

    final position = Duration(
      milliseconds: (controller.value.duration.inMilliseconds * value).toInt(),
    );

    setState(() => sliderValue = value);
    controller.seekTo(position);

    // Debounce thumbnail fetch
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      selectThumbnail(value);
    });
  }

  String formatTime(Duration duration) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(duration.inMinutes)}:${two(duration.inSeconds.remainder(60))}";
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || thumbnails.isEmpty) {
      return const SizedBox(
        height: 90,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final selectedPosition = Duration(
      milliseconds:
          (controller.value.duration.inMilliseconds * sliderValue).toInt(),
    );

    return Column(
      children: [
        Text(
          formatTime(selectedPosition),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            return GestureDetector(
              onTapDown: (details) {
                updateDragPosition(details.localPosition.dx, width);
              },
              onHorizontalDragUpdate: (details) {
                updateDragPosition(details.localPosition.dx,
                    width); // ← now fetches thumbnail too
              },
              onHorizontalDragEnd: (_) {
                _debounceTimer?.cancel(); // cancel pending debounce
                selectThumbnail(sliderValue); // final fetch on release
              },
              child: Container(
                height: 70,
                width: double.infinity,
                padding: EdgeInsets.all(5),
                decoration: BoxDecoration(
                    color: widget.boxcolor,
                    border: Border.all(color: widget.bordercolor, width: 0.8)),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Row(
                          children: thumbnails.map((file) {
                            return Expanded(
                              child: Image.file(
                                file,
                                height: 60,
                                fit: BoxFit.cover,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: (width * sliderValue) - 2,
                      top: -4,
                      bottom: -4,
                      child: Container(
                        width: 10,
                        decoration: BoxDecoration(
                          color: AppColor.colorPrimary,
                          border: Border.all(
                              color: AppColor.colorbordercolor, width: 1),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black54,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
