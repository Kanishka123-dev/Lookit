import 'package:flutter/material.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/models/MenuList.dart';

class Mkconnectedlist extends StatefulWidget {
  const Mkconnectedlist({Key? key}) : super(key: key);

  @override
  _MkconnectedlistState createState() => _MkconnectedlistState();
}

class _MkconnectedlistState extends State<Mkconnectedlist> {
  String searchQuery = "";
  List<Menu> godbytemple = [];
  bool isloading = false;

  @override
  void initState() {
    super.initState();
    loadfunctions();
  }

  Future<void> loadfunctions() async {
    getAccessstemplemenulist();
  }

  getAccessstemplemenulist() async {
    setState(() {
      isloading = true;
    });

    APIServices().get18goddetails().then((response) {
      print("Response: $response");
      Map<String, dynamic> decodedData = response.data;

      if (decodedData.containsKey("mkconnectedtemp")) {
        List<dynamic> selectedDateData = decodedData["mkconnectedtemp"];
        print("selectedDateData: $selectedDateData");
        setState(() {
          godbytemple =
              selectedDateData.map((item) => Menu.fromJson(item)).toList();
          isloading = false;
        });
        print("godbytemple: $godbytemple");
      } else {
        setState(() {
          godbytemple = []; // Handle invalid type
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: getgredientDecoration(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: isloading
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [fullScreenLoader()])
            : Column(
                children: [
                  SizedBox(
                    height: 20,
                  ),
                  godbytemple.length == 0
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: appText(
                                text: "No Data Found",
                                style: AppStyle.textAppStyle.copyWith(
                                    color: AppColor.colorTextMedium,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                          ),
                        )
                      : Expanded(
                          child: ListView.separated(
                            itemCount: godbytemple.length,
                            shrinkWrap: true,
                            scrollDirection: Axis.vertical,
                            itemBuilder: (context, index) {
                              return GestureDetector(
                                // onTap: () {
                                //   if (godbytemple[index].object ==
                                //       "calenderconnectedtemple") {
                                //     //  navigatePush(context, TopEightGods());
                                //   } else if (godbytemple[index].object ==
                                //       "tamilnadutemples") {
                                //     navigatePush(context, Templedistrictlist());
                                //   } else if (godbytemple[index].object ==
                                //       "parikarathalangal") {
                                //     navigatePush(
                                //         context, Parigaramdistrictlist());
                                //   } else if (godbytemple[index].object ==
                                //       "templeanditsbenefits") {
                                //     //  navigatePush(context, TopEightGods());
                                //   } else if (godbytemple[index].object ==
                                //       "godthalangal") {
                                //     navigatePush(context, Topeightgods());
                                //   }
                                // },
                                child: Container(
                                  margin: EdgeInsets.only(
                                      bottom: 10, left: 10, right: 10),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColor.colorPrimary,
                                          Colors.white
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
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
                                      ]
                                      // color: Constants.listColors[index].withOpacity(0.5),
                                      ),
                                  child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Image.asset(
                                          "assets/images/rasipalan/temple.png",
                                          height: 40,
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                appText(
                                                  textAlign: TextAlign.left,
                                                  text:
                                                      godbytemple[index].title,
                                                  style:
                                                      AppStyle.txtFieldHeader,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Icon(
                                              Icons.arrow_forward_ios_rounded),
                                        )
                                      ]),
                                ),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) {
                              return Container(height: 2);
                            },
                          ),
                        )
                ],
              ),
      ),
    );
  }
}
