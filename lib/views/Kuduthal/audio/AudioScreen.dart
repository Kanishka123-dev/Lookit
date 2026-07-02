import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../Providers/BaseProvider.dart';
import '../../../core/widgets/WidgetText.dart';

class AudioScreen extends StatelessWidget {
  final String type;
  final String typeName;

  const AudioScreen({Key? key, required this.type, required this.typeName})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BaseProvider>(
      create: (context) => BaseProvider(context, "audio", type),
      child: AudioScreenPage(),
    );
  }
}

class AudioScreenPage extends StatefulWidget {
  const AudioScreenPage({super.key});

  @override
  State<AudioScreenPage> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreenPage> {
  bool isLoading = true;
  late BaseProvider provider;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    if (provider.isPlaying) {
      provider.pause();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    provider = Provider.of<BaseProvider>(context);
    return Scaffold(
        appBar: AppBar(
            shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
            surfaceTintColor: AppColor.colorWhite,
            elevation: 3,
            title: Text(
              "மக்கள் நாட்காட்டி",
              style: AppStyle.txtTitle
                  .copyWith(fontSize: 20, color: AppColor.colorPrimary),
            )),
        body: Consumer<BaseProvider>(
            builder: (context, providerValue, child) => ListView.builder(
                  itemCount: providerValue.playlist.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        if (providerValue.currentIndex == index) {
                          if (providerValue.isPlaying) {
                            providerValue.pause();
                          } else {
                            providerValue.play();
                          }
                        } else {
                          providerValue.loadTrack(index, "");
                        }
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: 2),
                        color: AppColor.colorWhite,
                        padding: EdgeInsets.only(
                            left: 16, right: 16, top: 10, bottom: 10),
                        child: Row(
                          children: [
                            showSquareImage(
                                context: context,
                                height: 50,
                                width: 50,
                                border: false,
                                placeholder: AppImage.login,
                                imageURL: providerValue
                                    .playlist[index].fullImgPath
                                    .toString()),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  appText(
                                      text: providerValue.playlist[index].title
                                          .toString(),
                                      style: AppStyle.textStyleMedium.copyWith(
                                          fontSize: 14,
                                          color: AppColor.colorTextDark)),
                                  appText(
                                      text: providerValue
                                          .playlist[index].description
                                          .toString(),
                                      style: AppStyle.textStyleNormal.copyWith(
                                          fontSize: 12,
                                          color: AppColor.colorTextLabel))
                                ],
                              ),
                            ),
                            Icon(
                              providerValue.isPlaying &&
                                      providerValue.currentIndex == index
                                  ? Icons.pause
                                  : Icons.play_arrow,
                            )
                          ],
                        ),
                      ),
                    );
                  },
                )),
        bottomNavigationBar: Consumer<BaseProvider>(
          builder: (context, providerValue, child) => providerValue
                      .currentIndex >
                  -1
              ? Container(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16)),
                      gradient: LinearGradient(
                        colors: [
                          AppColor.colorPrimary,
                          const Color(0xFFFFD175)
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
                                imageURL: providerValue
                                    .playlist[providerValue.currentIndex]
                                    .fullImgPath
                                    .toString()),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  appText(
                                      text: providerValue
                                          .playlist[providerValue.currentIndex]
                                          .title
                                          .toString(),
                                      style: AppStyle.textStyleMedium.copyWith(
                                          fontSize: 14,
                                          color: AppColor.colorWhite)),
                                  appText(
                                      maxLines: 2,
                                      text: providerValue
                                          .playlist[providerValue.currentIndex]
                                          .description
                                          .toString(),
                                      style: AppStyle.textStyleNormal.copyWith(
                                          fontSize: 12,
                                          color: AppColor.colorWhite))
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
                )
              : Container(
                  height: 0,
                ),
        ));
  }

  String formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
