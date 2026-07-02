// ignore_for_file: unnecessary_overrides, avoid_print, use_build_context_synchronously, prefer_interpolation_to_compose_strings

import 'dart:convert';

import 'package:makkalcalendar/models/BannerListModel.dart';
import 'package:makkalcalendar/models/get_master_attributes_models.dart';
import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GetAttributesController extends GetxController {
  String? selectuserDefoult;
  RxBool isLoading = false.obs;
  GetMasterAttributesModels? getMasterAttributesModels;

  String? selectdateparams;
  @override
  void onInit() {
    super.onInit();
  }

  Future<GetMasterAttributesModels> getAttributesController(
    BuildContext context,
  ) async {
    isLoading.value = true;
    Get.deleteAll();
    Get.delete();
    try {
      print("Call Get Attributes Controller =======> :");

      var respons = await Dio().get(
          "https://tnreaders.in/mobile/get-master-attributes?type=all&appname=calendar");

      if (respons.statusCode == 200) {
        isLoading.value = false;
        Map<String, dynamic> userRespons = json.decode(respons.toString());

        print("Get Attributes Controller Rsponse =============>$respons");
        isLoading.value = false;
        update();

        getMasterAttributesModels =
            GetMasterAttributesModels.fromJson(userRespons);
        return GetMasterAttributesModels.fromJson(respons.data);
      } else {
        isLoading.value = false;
        update();
        return GetMasterAttributesModels.fromJson(respons.data);
      }
    } catch (e) {
      isLoading.value = false;
      print("Get Benner List Catch Error =============>$e");
      throw Exception('Failed to load  data: $e');
    }
  }
}
