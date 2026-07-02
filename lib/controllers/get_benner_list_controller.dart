// ignore_for_file: unnecessary_overrides, avoid_print, use_build_context_synchronously, prefer_interpolation_to_compose_strings

import 'dart:convert';

import 'package:makkalcalendar/models/BannerListModel.dart';
import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GetBennerListController extends GetxController {
  String? selectuserDefoult;
  RxBool isLoading = false.obs;
  BannerListModel? myTaskModel;

  String? selectdateparams;
  @override
  void onInit() {
    super.onInit();
  }

  Future<BannerListModel> getBennerList(
    BuildContext context,
  ) async {
    isLoading.value = true;
    Get.deleteAll();
    Get.delete();
    try {
      print("Call My Task =======> :");

      var respons =
          await Dio().get("https://tnreaders.in/mobile/get-banners/calendar");

      if (respons.statusCode == 200) {
        isLoading.value = false;
        Map<String, dynamic> userRespons = json.decode(respons.toString());

        print("Get Benner List =============>$respons");
        isLoading.value = false;
        update();

        myTaskModel = BannerListModel.fromJson(userRespons);
        return BannerListModel.fromJson(respons.data);
      } else {
        isLoading.value = false;
        update();
        return BannerListModel.fromJson(respons.data);
      }
    } catch (e) {
      isLoading.value = false;
      print("Get Benner List Catch Error =============>$e");
      throw Exception('Failed to load  data: $e');
    }
  }
}
