// ignore_for_file: unnecessary_overrides, avoid_print, use_build_context_synchronously, prefer_interpolation_to_compose_strings

import 'dart:convert';

import 'package:makkalcalendar/models/get_star_model.dart';
import 'package:dio/dio.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GetStarListController extends GetxController {
  String? selectuserDefoult;
  RxBool isLoading = false.obs;
  GetStarModel? getStarModel;
  String? selectdateparams;
  String? userRespons;
  @override
  void onInit() {
    super.onInit();
  }

  Future<GetStarModel> getStarList(
    BuildContext context,
  ) async {
    isLoading.value = true;
    Get.deleteAll();
    Get.delete();
    try {
      print("Get Star List =======> :");

      var respons = await Dio().get(
          "https://tnreaders.in/mobile/get-star-chandrastamam?type=அசுவினி&year=2024&=");
      if (respons.statusCode == 200) {
        isLoading.value = false;
        Map<String, dynamic> userRespons = json.decode(respons.toString());
        userRespons = userRespons;
        print("Get Star List Response =============>$respons");
        isLoading.value = false;
        update();
        getStarModel = GetStarModel.fromJson(userRespons);
        return GetStarModel.fromJson(respons.data);
      } else {
        isLoading.value = false;
        update();
        return GetStarModel.fromJson(respons.data);
      }
    } catch (e) {
      isLoading.value = false;
      print("Get Star List Catch Error =============>$e");
      throw Exception('Failed to load  data: $e');
    }
  }
}
