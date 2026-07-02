import 'package:flutter/material.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/views/ImageViewerScreen.dart';

class Templeview extends StatelessWidget {
  final Map<String, dynamic> jsondata;

  const Templeview({super.key, required this.jsondata});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColor.colorGrayLightHigh,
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
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
        ),
        body: SingleChildScrollView(
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            formatPageHeadertitle2(jsondata['name']),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () {
                  List<String> listImages = [];
                  listImages.add(jsondata['imageurl'].toString());
                  navigatePushCallBack(
                      context,
                      ImageViewerScreen(
                        imageIndex: 0,
                        listImages: listImages,
                      ));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    jsondata['imageurl'] ?? "https://via.placeholder.com/300",
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildTempleInfo("மூலவர்", jsondata['sourcegod']),
            _buildTempleInfo("இடம்", jsondata['location']),
            _buildTempleInfo("ஆலய வரலாறு", jsondata['history']),
            _buildTempleInfo("சிறப்புகள்", jsondata['palankal']),

            // _buildTempleInfo("பரிகாரம்", jsondata['remedies']),
          ],
        )));
  }
}

formatPageHeadertitle2(String title) {
  return Container(
    width: double.maxFinite,
    decoration: BoxDecoration(color: AppColor.brownyellow),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Text(
            textAlign: TextAlign.center,
            title,
            style: AppStyle.textStyleSemiBold
                .copyWith(color: AppColor.colorPrimary, fontSize: 15),
          ),
        ],
      ),
    ),
  );
}

_buildTempleInfo(String title, String? content) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppStyle.textStyleExtraBold
              .copyWith(fontSize: 14, color: AppColor.colorPrimary),
        ),
        Text(
          content ?? "தகவல் இல்லை",
          style: AppStyle.textStyleExtraBold
              .copyWith(fontSize: 14, color: AppColor.colorBlack),
        ),
        const Divider(),
        const SizedBox(height: 5),
      ],
    ),
  );
}
