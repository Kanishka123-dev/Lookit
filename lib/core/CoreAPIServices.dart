import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:makkalcalendar/models/function/functionmodal.dart';

import 'APIManager.dart';
import 'model/BaseResponse.dart';
import 'model/CommonAPIResponse.dart';
import 'model/ResultUpload.dart';

class CoreAPIServices {
  APIBaseManager baseAPIManager = APIBaseManager();
  APIBaseManager2 baseAPIManager2 = APIBaseManager2();
  APIAppManager appAPIManager = APIAppManager();
  APImediManager apImediManager = APImediManager();
  APIGoogleManager googleManager = APIGoogleManager();
  BaseResponse errorResponse = BaseResponse(status: false, message: "");
  CommonAPIResponse errorResponse1 = CommonAPIResponse(code: 500, message: "");
  Eventresponse errorResponse2 = Eventresponse(total: 0, data: []);

  formatError(errorMessage) {
    BaseResponse response = BaseResponse(status: false, message: "");
    if (errorMessage.toString().contains("Connection failed")) {
      response.message = " Please check the internet connection";
    } else {
      response =
          BaseResponse.fromJson(jsonDecode(errorMessage.message.toString()));
    }
    return response;
  }

  formatCodeError(errorMessage) {
    CommonAPIResponse response = CommonAPIResponse(code: 500, message: "");
    if (errorMessage.toString().contains("Connection failed")) {
      response.message = " Please check the internet connection";
    } else {
      response = CommonAPIResponse.fromJson(
          jsonDecode(errorMessage.message.toString()));
    }
    return response;
  }

  Future<String> getPolyline(
      String strSource, String strDestination, String apiKey) async {
    return await googleManager.dio.get("maps/api/directions/json",
        queryParameters: {
          'origin': strSource,
          'destination': strDestination,
          'key': apiKey
        }).then((response) async {
      return response.toString();
    }).onError((error, stackTrace) {
      return "Could not find address";
    });
  }

  Future<String> searchLocationFromPlaceAPI(
      String input, String location, String apiKey) async {
    return await googleManager.dio.get("maps/api/place/autocomplete/json",
        queryParameters: {
          'input': input,
          'language': "en",
          'components': "country:in",
          'key': apiKey
        }).then((response) async {
      return response.toString();
    }).onError((error, stackTrace) {
      return "Could not find address";
    });
  }

  Future<String> getAddressFromLatLng(String location, String apiKey) async {
    return await googleManager.dio.get("maps/api/geocode/json",
        queryParameters: {
          'latlng': location,
          'key': apiKey
        }).then((response) async {
      return response.toString();
    }).onError((error, stackTrace) {
      return "Could not find address";
    });
  }

  Future<String> getAddressFromPlaces(String placeId, String apiKey) async {
    return await googleManager.dio.get("maps/api/place/details/json",
        queryParameters: {
          'placeid': placeId,
          'key': apiKey
        }).then((response) async {
      return response.toString();
    }).onError((error, stackTrace) {
      return "Could not find address";
    });
  }

  Future<ResultUpload> postUploadImage(String imagePath, String folder) async {
    String fileName = imagePath.split('/').last;
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(imagePath, filename: fileName),
      "folder": folder
    });

    return await appAPIManager.dio
        .post("upload", data: formData)
        .then((response) {
      return ResultUpload.fromJson(response.data);
    }).onError((error, stackTrace) {
      error as DioException;
      errorResponse = formatError(error);
      return ResultUpload(
          status: errorResponse.status, message: errorResponse.message);
    });
  }

  Future<ResultUpload> postUploadTalents(String imagePath, String type) async {
    String fileName = imagePath.split('/').last;
    FormData formData = FormData.fromMap({
      "media": await MultipartFile.fromFile(imagePath, filename: fileName),
      "type": type
    });

    return await baseAPIManager.dio
        .post("upload-talent-media", data: formData)
        .then((response) {
      return ResultUpload.fromJson(response.data);
    }).onError((error, stackTrace) {
      error as DioException;
      errorResponse = formatError(error);
      return ResultUpload(
          status: errorResponse.status, message: errorResponse.message);
    });
  }
}
