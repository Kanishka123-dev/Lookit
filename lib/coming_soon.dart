import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:flutter/material.dart';


class ComingSoon extends StatelessWidget {
  ComingSoon({super.key});
  DateTime _selectedDate = DateTime.now();
  @override    
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shape: const Border(bottom: BorderSide(color: Color(0xFFA6A6A6))),
        surfaceTintColor: AppColor.colorWhite,
        elevation: 3,
        // backgroundColor: AppColor.colorWhite,


        centerTitle: true,
        title: SizedBox(
          // width: Get.width / 2.7,
          child: Column(
            children: [
              Text(
                "மக்கள் நாட்காட்டி 1",
                style: AppStyle.whithe14
                    .copyWith(fontSize: 20, color: AppColor.colorPrimary),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Text(
              'Coming Soon !',
              style: TextStyle(color: AppColor.colorBlack, fontSize: 30),
            ),
          )
        ],
      ),
    );
  }
}
