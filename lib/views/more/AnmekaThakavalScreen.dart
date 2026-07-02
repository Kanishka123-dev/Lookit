import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:flutter/material.dart';

import '../../Core/res/AppStyle.dart';
import '../Kuduthal/schedule/ScheduleTypesScreen.dart';
import '../../api_services/APIServices.dart';
import '../../core/utils/AppNavigator.dart';
import '../../core/utils/Constants.dart';
import '../../core/widgets/WidgetSupport.dart';
import '../../models/MenuList.dart';
import '../../models/spiritual/ResultSpiritualMenus.dart';
import '../Kuduthal/spiritual/SpiritualTypesScreen.dart';

class AnmekaThakavalScreen extends StatefulWidget {
  AnmekaThakavalScreen({super.key});

  @override
  State<AnmekaThakavalScreen> createState() => _AnmekaThakavalScreenState();
}

class _AnmekaThakavalScreenState extends State<AnmekaThakavalScreen> {
  bool isLoading = true;
  List<ResSpiritualMenu> listSpiritual = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      accessSpiritualLists(buildContext: context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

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
            "மக்கள் நாட்காட்டி",
            style: AppStyle.txtTitle
                .copyWith(fontSize: 20, color: AppColor.colorPrimary),
          ),
        ),
        body: Column(
          children: [
            formatListHeader("அறிந்து கொள்வோம்"),
            isLoading
                ? Expanded(child: fullScreenLoader())
                : Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.only(top: 10, bottom: 10),
                            child: Wrap(
                                children: List.generate(
                                    Constants.listTab15.length, (index) {
                              return InkWell(
                                  onTap: () {
                                    if (Constants.listTab15[index].object ==
                                        "spirtuallocationschedule") {
                                      navigatePush(
                                          context, ScheduleTypesScreen());
                                    } else {
                                      navigatePush(
                                          context,
                                          SpiritualTypesScreen(
                                              type: Constants
                                                  .listTab15[index].object,
                                              title: Constants
                                                  .listTab15[index].title));
                                    }
                                  },
                                  child: buildGridViewLayout(
                                      Constants.listTab15[index],
                                      8,
                                      screenWidth));
                            })),
                          )
                        ],
                      ),
                    ),
                  ),
          ],
        ));
  }

  buildGridViewLayout(Menu subMenu, int index, double screenWidth) {
    return Container(
        width: (screenWidth - 20),
        // height: 70,
        margin: EdgeInsets.all(5),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: Color(0xFFF5DBF5).withOpacity(0.8),

          // gradient: LinearGradient(
          //   colors: [, Colors.white],
          //   begin: Alignment.topLeft,
          //   end: Alignment.bottomRight,
          // ),
          // boxShadow: const [
          //   BoxShadow(
          //     color: Colors.grey,
          //     offset: Offset(
          //       1.0,
          //       1.0,
          //     ),
          //     blurRadius: 0.5,
          //     spreadRadius: 0.0,
          // )
          // ]
          // color: Constants.listColors[index].withOpacity(0.5),
        ),
        child: Padding(
            padding:
                const EdgeInsets.only(top: 10, bottom: 10, left: 16, right: 16),
            child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if (subMenu.image.toString() != "") ...[
                    CircleAvatar(
                        radius: 20,
                        backgroundColor: Constants.listColors[index],
                        child:
                            Image.asset(subMenu.image.toString(), height: 40)),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(subMenu.title,
                        textAlign: TextAlign.start,
                        style: AppStyle.textStyleBold.copyWith(fontSize: 14)),
                  ),
                  Icon(Icons.keyboard_arrow_right)
                ])));
  }

  accessSpiritualLists({required BuildContext buildContext}) {
    setState(() {
      isLoading = true;
    });
    APIServices().getAccessSpiritualMenuList().then((response) {
      listSpiritual = response.masterdat;
      Constants.listTab15.clear();
      for (int i = 0; i < listSpiritual.length; i++) {
        Constants.listTab15.add(Menu(
            title: listSpiritual[i].displayName,
            image: "",
            object: listSpiritual[i].name));
      }
      setState(() {
        isLoading = false;
      });
    });
  }
}
