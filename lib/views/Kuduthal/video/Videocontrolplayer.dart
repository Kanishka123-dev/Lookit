import 'dart:io';

import 'package:flutter/material.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class VideoPlayerPage extends StatefulWidget {
  final String videoUrl; // network or file path
  final String? title;
  final String? thumbnail;
  final bool autoPlay;
  final bool looping;

  const VideoPlayerPage({
    Key? key,
    required this.videoUrl,
    this.title,
    this.thumbnail,
    this.autoPlay = true,
    this.looping = false,
  }) : super(key: key);

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage>
    with WidgetsBindingObserver {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _isInitializing = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      // Choose appropriate controller based on url type
      if (widget.videoUrl.startsWith('http') ||
          widget.videoUrl.startsWith('https')) {
        _videoController = VideoPlayerController.network(widget.videoUrl);
      } else {
        // local file or asset (you can extend to support assets)
        _videoController = VideoPlayerController.file(
          File(widget.videoUrl), // uncomment if passing file path
          // For assets use VideoPlayerController.asset(widget.videoUrl)
        );
        // NOTE: If using file or asset adjust accordingly.
      }

      await _videoController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoController,

        autoPlay: widget.autoPlay,
        looping: widget.looping,
        allowFullScreen: true,
        allowPlaybackSpeedChanging: true,
        // Custom aspect ratio fallback
        aspectRatio: _videoController.value.aspectRatio > 0
            ? _videoController.value.aspectRatio
            : 16 / 9,
        allowMuting: true,
        showControlsOnInitialize: false,
        errorBuilder: (context, errorMsg) {
          return Center(
            child: Text(
              errorMsg,
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
        materialProgressColors: ChewieProgressColors(
          playedColor: Theme.of(context).colorScheme.primary,
          handleColor: Theme.of(context).colorScheme.secondary,
          backgroundColor: Colors.grey.shade300,
          bufferedColor: Colors.grey.shade400,
        ),
      );

      // Optional: listen to controller changes if you want custom UI
      _videoController.addListener(_videoListener);
    } catch (e, st) {
      _error = e.toString();
      debugPrint('Video init error: $e\n$st');
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  void _videoListener() {
    // Example: you could update UI for buffering/duration etc.
    if (!mounted) return;
    final value = _videoController.value;
    // debugPrint('position: ${value.position} buffering: ${value.isBuffering}');
    // you can setState here if needed for custom overlays
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pause on background; resume when resumed if you want
    if (_videoController.value.isInitialized) {
      if (state == AppLifecycleState.paused) {
        _videoController.pause();
      } else if (state == AppLifecycleState.resumed && widget.autoPlay) {
        // do not auto resume always — optional behavior
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoController.removeListener(_videoListener);
    _chewieController?.dispose();
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        title: Text(
          "Video",
          style: AppStyle.txtTitle
              .copyWith(fontSize: 20, color: AppColor.colorPrimary),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
          onPressed: () {
            navigatePop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildPlayer(),
            Text(
              widget.title ?? "Video",
              style: AppStyle.textStyleSemiBold
                  .copyWith(fontSize: 15, color: AppColor.colorwhite),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer() {
    if (_isInitializing) {
      return const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return SizedBox(
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  widget.thumbnail!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Center(child: Image.asset(AppImage.login)),
                    );
                  },
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 110,
                  padding: const EdgeInsets.all(8),
                  color: Colors.black54,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Check your Internet",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _initializePlayer,
                          icon: const Icon(Icons.refresh),
                          label: const Text("Retry"),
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

    if (_chewieController == null || !_videoController.value.isInitialized) {
      return const SizedBox(
        height: 300,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Chewie wraps the VideoPlayer with controls and fullscreen handling
    return AspectRatio(
      aspectRatio: _chewieController!.aspectRatio!,
      child: Chewie(
        controller: _chewieController!,
      ),
    );
  }
}
