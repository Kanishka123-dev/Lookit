import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../Core/res/AppColor.dart';
import '../../../Core/res/AppStyle.dart';
import '../../../core/utils/AppNavigator.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String url;
  final String title;

  VideoPlayerScreen({super.key, required this.url, required this.title});

  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool isAPILoading = true;
  late VideoPlayerController _videoController;
  bool _isBuffering = true;
  String currentPosition = "0:00";
  bool isplaying = false;

  @override
  void initState() {
    super.initState();
    print(widget.url);
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.url))
      ..initialize().then((_) {
        setState(() {
          _isBuffering = false;
        });
      })
      ..setLooping(true);

    _videoController.addListener(() {
      if (_videoController.value.isInitialized) {
        final position = _videoController.value.position;
        setState(() {
          currentPosition =
              "${position.inMinutes}:${(position.inSeconds % 60).toString().padLeft(2, '0')}";
        });
      }
      if (!isplaying) isplaying = _videoController.value.isPlaying;
    });
  }

  @override
  void dispose() {
    _videoController.removeListener(() {}); // Clean up the listener
    _videoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorWhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorWhite,
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        title: Text(
          widget.title,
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
      body: Center(
        child: _isBuffering
            ? const CircularProgressIndicator() // Show loader while buffering
            : Column(
                children: [
                  AspectRatio(
                    aspectRatio: _videoController.value.aspectRatio,
                    child: VideoPlayer(_videoController),
                  ),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Image.asset(
                              "assets/images/play/img_play_back.png",
                              height: 25,
                              width: 25),
                          onPressed: () {
                            setState(() {
                              var current =
                                  _videoController.value.position.inSeconds;
                              _videoController
                                  .seekTo(Duration(seconds: current - 10));
                            });
                          },
                        ),
                        IconButton(
                          icon: Image.asset(
                              isplaying
                                  ? "assets/images/play/img_pause.png"
                                  : "assets/images/play/img_play.png",
                              height: 25,
                              width: 25),
                          onPressed: () {
                            setState(() {
                              isplaying = !isplaying;
                              _videoController.value.isPlaying
                                  ? _videoController.pause()
                                  : _videoController.play();
                            });
                          },
                        ),
                        IconButton(
                          icon: Image.asset(
                              "assets/images/play/img_play_forward.png",
                              height: 25,
                              width: 25),
                          onPressed: () {
                            setState(() {
                              var current =
                                  _videoController.value.position.inSeconds;
                              _videoController
                                  .seekTo(Duration(seconds: current + 10));
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
