import 'dart:async';
import 'dart:developer';
import 'dart:io';
import '../core/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class ViewReelWidget extends StatefulWidget {
  final String vimeoId;
  final bool autoPlay;
  const ViewReelWidget(
      {super.key, required this.vimeoId, this.autoPlay = false});
  @override
  _ViewReelWidgetState createState() => _ViewReelWidgetState();
}

class _ViewReelWidgetState extends State<ViewReelWidget>
    with SingleTickerProviderStateMixin {
  InAppWebViewController? webViewController;
  late AnimationController animationController;
  late Animation<double> animation;
  bool isVideoLoaded = false;

  double videoProgress = 0.0;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    animation =
        Tween<double>(begin: 0.5, end: 1.0).animate(animationController);
    log("Vimeo id in package===>${widget.vimeoId}");
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final url = URLRequest(url: WebUri(getPath()));

    return Stack(
      children: [
        InAppWebView(
            initialSettings: InAppWebViewSettings(
                useShouldOverrideUrlLoading: true,
                mediaPlaybackRequiresUserGesture: false,
                allowsInlineMediaPlayback: true),
            initialUrlRequest: url,
            shouldOverrideUrlLoading: shouldOverrideUrlLoading,
            onProgressChanged: (controller, progress) {
              setState(() {
                videoProgress = progress / 100.0;
                isVideoLoaded = progress == 100;
              });
            },
            onWebViewCreated: (controller) {
              webViewController = controller;
            }),
        if (!isVideoLoaded)
          const Center(
            child: AppLoader(),
          ),
        !isVideoLoaded == true
            ? Container(
                color: Colors.black,
              )
            : SizedBox.shrink(),
      ],
    );
  }

  // Override URL loading
  Future<NavigationActionPolicy> shouldOverrideUrlLoading(
      InAppWebViewController controller,
      NavigationAction navigationAction) async {
    if (Platform.isIOS) {
      if (navigationAction.request.url?.toString() == "https://vimeo.com/") {
        return NavigationActionPolicy.CANCEL;
      }

      if (navigationAction.request.url?.toString() == getPath()) {
        return NavigationActionPolicy.ALLOW;
      }
    }
    return NavigationActionPolicy.CANCEL;
  }

  String getPath() {
    log("Reel Vedio URL ------------------->" +
        "https://player.vimeo.com/video/${widget.vimeoId}?transparent=0&controls=0&autoplay=${widget.autoPlay}&loop=1&pip=0");
    return "https://player.vimeo.com/video/${widget.vimeoId}?transparent=0&controls=0&autoplay=${widget.autoPlay}&loop=1&pip=0";
  }
}
