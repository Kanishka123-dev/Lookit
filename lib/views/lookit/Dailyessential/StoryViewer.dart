import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

enum StoryType { image, video }

class StoryModel {
  final String url;
  final StoryType type;
  bool isSeen;

  StoryModel({
    required this.url,
    required this.type,
    this.isSeen = false,
  });
}

class StoryViewer extends StatefulWidget {
  final List<StoryModel> stories;
  final int startIndex;

  const StoryViewer({
    super.key,
    required this.stories,
    required this.startIndex,
  });

  @override
  State<StoryViewer> createState() => _StoryViewerState();
}

class _StoryViewerState extends State<StoryViewer> {
  int currentIndex = 0;
  Timer? timer;
  double progress = 0;
  bool isPaused = false;

  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.startIndex;
    loadStory();
  }

  @override
  void dispose() {
    timer?.cancel();
    _videoController?.dispose();
    super.dispose();
  }

  // ---------------- STORY LOGIC ----------------

  void loadStory() async {
    timer?.cancel();
    progress = 0;

    final story = widget.stories[currentIndex];
    story.isSeen = true;

    if (story.type == StoryType.video) {
      _videoController?.dispose();

      _videoController = VideoPlayerController.network(story.url);
      await _videoController!.initialize();

      int duration = _videoController!.value.duration.inSeconds;

      if (duration <= 0 || duration > 30) {
        duration = 30;
      }

      _videoController!.play();
      startTimer(duration);
    } else {
      startTimer(20); // image = 20 sec
    }

    setState(() {});
  }

  void startTimer(int seconds) {
    timer = Timer.periodic(
      const Duration(milliseconds: 300),
      (t) {
        if (isPaused) return;

        setState(() {
          progress += 0.3 / seconds;
        });

        if (progress >= 1) {
          nextStory();
        }
      },
    );
  }

  void nextStory() {
    timer?.cancel();
    _videoController?.pause();

    if (currentIndex < widget.stories.length - 1) {
      currentIndex++;
      loadStory();
    } else {
      Navigator.pop(context);
    }
  }

  void prevStory() {
    if (currentIndex > 0) {
      currentIndex--;
      loadStory();
    }
  }

  void pauseStory() {
    isPaused = true;
    _videoController?.pause();
  }

  void resumeStory() {
    isPaused = false;
    _videoController?.play();
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[currentIndex];

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onLongPressStart: (_) => pauseStory(),
        onLongPressEnd: (_) => resumeStory(),
        onTapUp: (details) {
          final width = MediaQuery.of(context).size.width;
          details.localPosition.dx < width / 2 ? prevStory() : nextStory();
        },
        child: Stack(
          children: [
            Center(
              child: story.type == StoryType.video
                  ? (_videoController != null &&
                          _videoController!.value.isInitialized
                      ? AspectRatio(
                          aspectRatio: _videoController!.value.aspectRatio,
                          child: VideoPlayer(_videoController!),
                        )
                      : const CircularProgressIndicator(
                          color: Colors.white,
                        ))
                  : Image.network(
                      story.url,
                      fit: BoxFit.contain,
                    ),
            ),
            Positioned(
              top: 40,
              left: 12,
              right: 12,
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
