import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../Core/res/AppColor.dart';
import '../../Core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../models/gallery/ResultAssets.dart';
import 'AssetsDetailsScreen.dart';

class AssetsManageScreen extends StatefulWidget {
  final String category;

  const AssetsManageScreen({super.key, required this.category});

  @override
  _AssetsManageScreenState createState() => _AssetsManageScreenState();
}

class _AssetsManageScreenState extends State<AssetsManageScreen> {
  String appname = 'makkalcalendar';

  int currentPage = 1;
  int pageSize = 20;
  List<ResAssets> listAssets = [];
  bool isLoading = true;
  String title = "";

  @override
  void initState() {
    super.initState();
    if (widget.category == Constants.whatsappCategory) {
      title = "Whatsapp தொகுப்பு";
    }
    if (widget.category == Constants.galleryCategory) {
      title = "கேலரி தொகுப்பு";
    }
    if (widget.category == Constants.specialInfoCategory) {
      title = "விசேஷ தகவல்கள்";
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessAssetsContentList();
    });
  }

  apiAccessAssetsContentList() {
    if (currentPage == 1) {
      setState(() {
        isLoading = true;
      });
    }
    APIServices()
        .getAccessAssetListByUser(Constants.strUserId, pageSize, currentPage,
            "gallery", widget.category)
        .then((response) async {
      List<ResAssets> listGalleryTemp = response.data;

      if (currentPage == 1) {
        listAssets.clear();
      }
      listAssets.addAll(listGalleryTemp);

      setState(() {
        isLoading = false;
      });
      if (listGalleryTemp.length > 0) {
        currentPage++;
        apiAccessAssetsContentList();
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
          surfaceTintColor: AppColor.colorWhite,
          elevation: 3,
          title: Text(
            title,
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
        ),
        body: isLoading
            ? fullScreenLoader()
            : listAssets.isEmpty
            ? Center(
          child: Text(
            'No data found',
            style: TextStyle(
              color: Colors.orange[900],
            ),
          ),
        )
            : SafeArea(
            child: ListView.builder(
              itemCount: listAssets.length,
              itemBuilder: (context, index) {
                final news = listAssets[index];
                return AssetCard(info: news);
              },
            )));
  }
}

class AssetCard extends StatefulWidget {
  final ResAssets info;

  const AssetCard({Key? key, required this.info}) : super(key: key);

  @override
  _AssetCardState createState() => _AssetCardState();
}

class _AssetCardState extends State<AssetCard> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AssetsDetailsScreen(id: widget.info.id.toString())));
      },
      child: Container(
        height: 110,
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 16),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  blurRadius: 20,
                  spreadRadius: 0,
                  offset: const Offset(0, 0),
                  color: Colors.black.withOpacity(0.1))
            ]),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              child: Image.network(
                widget.info.fullImgPath.toString(),
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (BuildContext context, Object error,
                    StackTrace? stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: Center(child: Image.asset(AppImage.login)),
                  );
                },
              ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  appText(
                      text: DateFormat.yMMMd().format(
                          DateTime.parse(widget.info.createdAt.toString())),
                      style: AppStyle.txtFieldHeader
                          .copyWith(fontSize: 10, color: AppColor.colorGray)),
                  appText(
                    text: widget.info.title,
                    style: AppStyle.txtFieldValue
                        .copyWith(fontWeight: FontWeight.w600, fontSize: 16),
                    maxLines: 2,
                  ),
                  appText(
                    text: widget.info.city.toString() +
                        ", " +
                        widget.info.state.toString(),
                    style: AppStyle.txtFieldValue
                        .copyWith(fontWeight: FontWeight.w400, fontSize: 12),
                  ),
                  Spacer(),
                  if (widget.info.status == 'disable') ...[
                    Row(
                      children: [
                        Spacer(),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  bottomRight: Radius.circular(15)),
                              color: Colors.red),
                          padding: const EdgeInsets.only(
                              left: 10.0, right: 10, top: 5, bottom: 5),
                          child: Text('Disabled',
                              textAlign: TextAlign.end,
                              style: AppStyle.textAppStyle.copyWith(
                                  color: AppColor.colorWhite, fontSize: 10)),
                        ),
                      ],
                    ),
                  ],
                  if (widget.info.status == 'allow') ...[
                    Row(
                      children: [
                        Spacer(),
                        Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(15),
                                  bottomRight: Radius.circular(15)),
                              color: Colors.green),
                          padding: const EdgeInsets.only(
                              left: 10.0, right: 10, top: 5, bottom: 5),
                          child: Text('Approved',
                              textAlign: TextAlign.end,
                              style: AppStyle.textAppStyle.copyWith(
                                  color: AppColor.colorWhite, fontSize: 10)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
