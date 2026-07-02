import 'package:flutter_svg/svg.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/ResultInfoNotification.dart';
import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parse;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../Core/res/AppColor.dart';
import '../Core/res/AppStyle.dart';
import '../Providers/BaseProvider.dart';
import '../api_services/APIServices.dart';
import '../core/res/AppImage.dart';
import '../core/utils/AppNavigator.dart';
import '../core/utils/Support.dart';
import '../core/widgets/WidgetText.dart';
import 'Kuduthal/video/VideoPlayerScreen.dart';

class InfoNotificationScreen extends StatefulWidget {
  final String id;

  const InfoNotificationScreen({super.key, required this.id});

  @override
  _InfoNotificationScreenState createState() => _InfoNotificationScreenState();
}

class _InfoNotificationScreenState extends State<InfoNotificationScreen> {
  bool isAPILoading = true;
  double _fontSize = 16.0;
  final double _maxFontSize = 24.0;
  final double _minFontSize = 12.0;
  bool showAudio = false;

  late final WebViewController controller;
  ResInfoNotification info = ResInfoNotification(
      id: "",
      notificationType: "",
      seoSlug: "",
      notificationTitle: "",
      notificationContent: "");

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessNotificationInformation();
    });
  }



  @override
  void dispose() {
    super.dispose();
    controller.clearCache();
  }

  String extractTextFromHtml(String htmlString) {
    dom.Document document = parse(htmlString);
    return document.body?.text ?? '';
  }

  apiAccessNotificationInformation() {
    setState(() {
      isAPILoading = true;
    });
    APIServices().getAccessInfoNotification(widget.id).then((response) {
      setState(() {
        info = response.notificationcontent!;
        loadContent();
        isAPILoading = false;
      });
    });
  }

  // Inject JavaScript to adjust viewport for proper scaling

  loadContent() {
    controller = WebViewController()
      ..setUserAgent("random")
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {
            if (url.contains("mailto:")) {
              launchURL(Uri.parse(url));
              controller.goBack();
            } else if (url.contains("tel:")) {
              launchURL(Uri.parse(url));
              controller.goBack();
            }
          },
          onPageFinished: (String url) async {
            if (url.contains("mailto:")) {
              controller.goBack();
            } else if (url.contains("tel:")) {
              controller.goBack();
            }
          },
          onWebResourceError: (WebResourceError error) {
            toast(error);
          },
        ),
      )
      ..loadHtmlString(info.notificationContent.toString());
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
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColor.colorPrimary),
            onPressed: () {
              navigatePop(context);
            },
          ),
          title: Text(
            isAPILoading ? 'Loading...' : info.notificationTitle.toString(),
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
          actions: [
            Container(
              alignment:
              Alignment.centerRight,
              child: IconButton(
                padding:
                EdgeInsets.all(0),
                onPressed: () {
                  String slug = info.seoSlug.toString();
                  if (!slug.contains(
                      "https://www")) {
                    slug = slug.replaceAll(
                        "https://",
                        "https://www.");
                  }
                  Share.share( "மக்கள் நாட்காட்டி" + "\n\n" + info.notificationTitle! +
                      "\n\n" +
                      info.notificationContent.toString());
                },
                icon: SvgPicture.asset(
                  AppImage
                      .ic_share_post,
                  height: 30,
                  color: AppColor
                      .colorPrimary,
                ),
              ),
            ),

            if (info.audioPath != null && info.audioPath != "")
              Consumer<BaseProvider>(
                  builder: (context, providerValue, child) => IconButton(
                      onPressed: () {
                        showAudio = true;
                        providerValue.loadTrack(
                            -2, info.FullAudioPath.toString());
                      },
                      icon: CircleAvatar(
                          backgroundColor: AppColor.colorPrimaryLight,
                          child: Icon(
                            Icons.multitrack_audio,
                            color: AppColor.colorBlack,
                          )))),
            if (info.videoPath != null && info.videoPath != "")
              IconButton(
                  onPressed: () {
                    navigatePush(
                        context,
                        VideoPlayerScreen(
                            title: info.notificationTitle.toString(),
                            url: info.FullVideoPath.toString()));
                  },
                  icon: CircleAvatar(
                      backgroundColor: AppColor.colorPrimaryLight,
                      child: Icon(
                        Icons.video_collection_outlined,
                        color: AppColor.colorBlack,
                      ))),
          ],
        ),
        body: isAPILoading
            ? fullScreenLoader()
            : Container(
                padding: EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      appText(
                          text: info.notificationTitle.toString(),
                          style: AppStyle.textStyleSemiBold
                              .copyWith(fontSize: 20)),
                      appText(
                          text: extractTextFromHtml(
                              info.notificationContent.toString()),
                          style: TextStyle(fontSize: _fontSize)),
                    ],
                  ),
                ),
                // WebViewWidget(controller: controller),
              ),
        bottomNavigationBar: Consumer<BaseProvider>(
            builder: (context, providerValue, child) => !showAudio
                ? Container(height: 0)
                : Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16)),
                        gradient: LinearGradient(
                          colors: [
                            AppColor.colorPrimary,
                            const Color(0xFFFFD175),
                          ],
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.grey,
                            offset: Offset(
                              1.0,
                              1.0,
                            ),
                            blurRadius: 0.5,
                            spreadRadius: 0.0,
                          )
                        ]),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              showSquareImage(
                                  context: context,
                                  height: 50,
                                  width: 50,
                                  border: false,
                                  placeholder: AppImage.login,
                                  imageURL: ""),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    appText(
                                        text: info.notificationTitle.toString(),
                                        maxLines: 2,
                                        style: AppStyle.textStyleMedium
                                            .copyWith(
                                                fontSize: 14,
                                                color: AppColor.colorWhite)),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                      icon: Icon(Icons.skip_previous,
                                          color: AppColor.colorWhite, size: 24),
                                      onPressed: () {
                                        providerValue.previousTrack();
                                      }),
                                  IconButton(
                                      icon: Icon(
                                        providerValue.isPlaying
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                        size: 24,
                                        color: AppColor.colorWhite,
                                      ),
                                      onPressed: () {
                                        if (providerValue.isPlaying) {
                                          providerValue.pause();
                                        } else {
                                          providerValue.play();
                                        }
                                      }),
                                  IconButton(
                                      icon: Icon(Icons.skip_next,
                                          color: AppColor.colorWhite, size: 24),
                                      onPressed: () {
                                        providerValue.nextTrack();
                                      }),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Stack(
                          children: [
                            StreamBuilder<Duration?>(
                              stream: providerValue.audioPlayer.positionStream,
                              builder: (context, snapshot) {
                                final position = snapshot.data ?? Duration.zero;
                                final total =
                                    providerValue.audioPlayer.duration ??
                                        Duration.zero;
                                return Slider(
                                  activeColor: AppColor.colorPrimary,
                                  thumbColor: AppColor.colorPrimary,
                                  value: position.inSeconds.toDouble(),
                                  max: total.inSeconds.toDouble(),
                                  onChanged: (value) {
                                    providerValue.audioPlayer
                                        .seek(Duration(seconds: value.toInt()));
                                  },
                                );
                              },
                            ),
                            Container(
                              padding: EdgeInsets.only(right: 25),
                              child: Row(
                                children: [
                                  Spacer(),
                                  appText(
                                      text: formatDuration(providerValue
                                                  .audioPlayer.duration ??
                                              Duration.zero)
                                          .toString(),
                                      style: AppStyle.textStyleSemiBold
                                          .copyWith(color: AppColor.colorWhite))
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )));
  }

  String formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
