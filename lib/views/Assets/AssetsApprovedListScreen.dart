import 'package:cached_network_image/cached_network_image.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../../Core/res/AppColor.dart';
import '../../Core/res/AppStyle.dart';
import '../../api_services/APIServices.dart';
import '../../core/res/AppImage.dart';
import '../../models/gallery/ResultAssets.dart';
import 'AssetsDetailsScreen.dart';

class AssetsApprovedListScreen extends StatefulWidget {
  final String category;

  const AssetsApprovedListScreen({super.key, required this.category});

  @override
  _AssetsApprovedListScreenState createState() =>
      _AssetsApprovedListScreenState();
}

class _AssetsApprovedListScreenState extends State<AssetsApprovedListScreen> {
  String appname = 'makkalcalendar';

  int currentPage = 1;
  int pageSize = 20;
  List<ResAssets> listAssets = [];
  bool isLoading = true;
  String title = "";

  @override
  void initState() {
    super.initState();
    if (widget.category == "Whatsapp") {
      title = "Whatsapp தொகுப்பு";
    }
    if (widget.category == "specialtemples") {
      title = "கேலரி தொகுப்பு";
    }
    if (widget.category == "specialfestive") {
      title = "விசேஷ தகவல்கள்";
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      apiAccessAssetsApprovedContentList();
    });
  }

  apiAccessAssetsApprovedContentList() {
    if (currentPage == 1) {
      setState(() {
        isLoading = true;
      });
    }
    APIServices()
        .getAccessGalleryImages(pageSize, currentPage, widget.category)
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
        apiAccessAssetsApprovedContentList();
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
        backgroundColor: AppColor.colorWhite,
        appBar: AppBar(
          backgroundColor: AppColor.colorWhite,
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
                builder: (context) =>
                    AssetsDetailsScreen(id: widget.info.id.toString())));
      },
      child: Container(
        // height: 110,
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                  blurRadius: 5,
                  spreadRadius: 0,
                  offset: const Offset(0, 3),
                  color: const Color.fromARGB(255, 86, 85, 85).withOpacity(0.9))
            ]),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CustomCachedImage(
              widget.info.fullImgPath.toString(),
              double.infinity,
              200,
              BoxFit.cover,
            ),
            // ClipRRect(
            //   // padding: EdgeInsets.all(10),
            //   child: CachedNetworkImage(
            //     imageUrl: widget.info.fullImgPath.toString(),
            //     fit: BoxFit.cover,
            //     placeholder: (context, url) => Shimmer.fromColors(
            //       baseColor: Colors.grey[300]!,
            //       highlightColor: Colors.grey[100]!,
            //       child: Container(
            //         color: Colors.grey[300],
            //       ),
            //     ),
            //     errorWidget: (context, url, error) => Container(
            //       color: Colors.grey[200],
            //       child: Center(child: Image.asset(AppImage.login)),
            //     ),
            //   ),
            // ),
            SizedBox(height: 10),
            // appText(
            //     text: DateFormat.yMMMd()
            //         .format(DateTime.parse(widget.info.createdAt.toString())),
            //     style: AppStyle.txtFieldHeader
            //         .copyWith(fontSize: 10, color: AppColor.colorGray)),
            appText(
              text: widget.info.title,
              style: AppStyle.textStyleSemiBold
                  .copyWith(fontWeight: FontWeight.w600, fontSize: 16),
              maxLines: 2,
            ),
            appText(
              text: widget.info.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppStyle.textStyleNormal
                  .copyWith(fontWeight: FontWeight.w400, fontSize: 13),
            ),
            // appText(
            //   text: widget.info.city.toString() +
            //       ", " +
            //       widget.info.state.toString(),
            //   style: AppStyle.txtFieldValue
            //       .copyWith(fontWeight: FontWeight.w400, fontSize: 12),
            // ),
          ],
        ),
      ),
    );
  }
}
