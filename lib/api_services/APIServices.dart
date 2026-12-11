import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/core/APIManager.dart';
import 'package:makkalcalendar/core/model/CommonAPIResponse.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/models/CategoryModelList.dart';
import 'package:makkalcalendar/models/Rasipalanmodal.dart';
import 'package:makkalcalendar/models/ResultUserInfo.dart';
import 'package:makkalcalendar/models/function/functionmodal.dart';
import 'package:makkalcalendar/models/gallery/ResultAssetsTypes.dart';
import 'package:makkalcalendar/models/home/Categorybymodal.dart';
import 'package:makkalcalendar/models/home/Homeapimodal.dart';
import 'package:makkalcalendar/models/home/Referralresponse.dart';
import 'package:makkalcalendar/models/home/Spotlightmodal.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:makkalcalendar/models/rasipalanmodals/sanipeyarchimodal.dart';
import 'package:makkalcalendar/models/news/ResultCommon.dart';
import 'package:makkalcalendar/models/news/ResultLikes.dart';
import 'package:makkalcalendar/models/profiles/ResultServiceBookingHistory.dart';
import 'package:makkalcalendar/models/spiritual/ResultSpiritualTypes.dart';
import 'package:makkalcalendar/monthlydata.dart';
import 'package:makkalcalendar/models/Createrdashmodel.dart';
import 'package:makkalcalendar/views/lookit/Explore/Lookitsubcategory.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Monthlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Yearlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/weeklyrasipalan.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import '../core/APIConfig.dart';
import '../core/CoreAPIServices.dart';
import '../core/model/BaseResponse.dart';
import '../core/utils/Constants.dart';
import '../core/utils/PreferencesManager.dart';
import '../models/ResultCategories.dart';
import '../models/ResultInfoNotification.dart';
import '../models/ResultInfoVideos.dart';
import '../models/ResultOTP.dart';
import '../models/ResultSettings.dart';
import '../models/gallery/ResultAssets.dart';
import '../models/news/ResultComments.dart';
import '../models/news/ResultNews.dart';
import '../models/profiles/ResultAstroProfile.dart';
import '../models/profiles/ResultServiceProvider.dart';
import '../models/schedule/ResultScheduleDetails.dart';
import '../models/schedule/ResultScheduleList.dart';
import '../models/spiritual/ResultSpiritualMenus.dart';
import '../models/spiritual/ResultSpiritualTypeDetails.dart';
import 'package:makkalcalendar/models/game/Pollquestionresponse.dart';

class APIServices extends CoreAPIServices {
  Future<ResultSettings> getAccessAppSetting() async {
    return await appAPIManager.dio
        .get("settings")
        .then((response) {
          return ResultSettings.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultSettings(
            status: false,
            message: errorResponse.message,
            data: null,
          );
        });
  }

  Future<ResultInfoNotificationList> getGodImage(todayDate) async {
    return await baseAPIManager.dio
        .get("pick-god-image/$todayDate")
        .then((response) {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultOTP> postSendOTP(
    strMobileNumber,
    String strName,
    String strReferralCode,
    String strDeviceId,
  ) async {
    return await appAPIManager.dio
        .post(
          "calendar-sendotp-ref",
          data: {
            'mobile': strMobileNumber,
            'name': strName,
            'referal_name': strReferralCode,
            'device_id': strDeviceId,
          },
        )
        .then((response) {
          return ResultOTP.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          return ResultOTP(
            code: errorResponse1.code,
            message: errorResponse1.message,
            mobile: '',
            otp: "",
            onboarding: 0,
          );
        });
  }

  Future<CommonAPIResponse> postMobileLogin(
    strMobileNumber,
    strOTP,
    strDeviceId,
    strFCMToken,
    strDeviceInfo,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post(
          "verifyotp",
          data: {
            'mobile': strMobileNumber,
            'otp': strOTP,
            'device_id': strDeviceId,
            'fcm_token': strFCMToken,
            'device_info': strDeviceInfo,
          },
        )
        .then((response) async {
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postMobilenewlogin(
    strMobileNumber,
    strOTP,
    strDeviceId,
    strFCMToken,
    strDeviceInfo,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post(
          "verifyotpnew",
          data: {
            'mobile': strMobileNumber,
            'otp': strOTP,
            'device_id': strDeviceId,
            'fcm_token': strFCMToken,
            'device_info': strDeviceInfo,
          },
        )
        .then((response) async {
          print(response.data);
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
          print(finalResponse.message);
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postMobilelookit2login(
    strMobileNumber,
    strname,
    Stremail,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(
      code: 500,
      message: "OTP Send failed",
    );
    await appAPIManager.dio
        .post(
          "send-otp-existing-user",
          data: {'mobile': strMobileNumber, 'name': strname, 'email': Stremail},
        )
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "Sent OTP Successfully";

          print("Sent OTP Successfully");
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
          print(finalResponse.message);
        });
    return Future.value(finalResponse);
  }

  Future<CommonLoginResponse> postMobilelookitchecklogin(
    String mobile,
    String name,
    String email,
  ) async {
    try {
      final response = await appAPIManager.dio.post(
        "send-otp-existing-user",
        data: {"mobile": mobile, "name": name, "email": email},
      );

      return CommonLoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      errorResponse1 = formatCodeError(e);

      return CommonLoginResponse(
        status: false,
        message: "OTP Send failed",
        register: false,
      );
    }
  }

  Future<CommonAPIResponse> postMobilelookit2otpverify({
    required strMobileNumber,
    required strotp,
    required strFCMToken,
    required deviceid,
    required deviceinfo,
  }) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(
      code: 500,
      message: "OTP Send failed",
    );
    await appAPIManager.dio
        .post(
          "verify-otp",
          data: {
            'mobile': strMobileNumber,
            'otp': strotp,
            'device_id': deviceid,
            'fcm_token': Constants.fcmToken,
            'device_info': deviceinfo,
          },
        )
        .then((response) async {
          print(response.data);
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();

          finalResponse.code = 200;
          finalResponse.message = "Login verify successfully";
        })
        .onError((error, stackTrace) {
          finalResponse.code = 500;
          finalResponse.message = "OTP mismatch or expired, please try again";
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postMobileemptylogin(
    BuildContext context,
    strMobileNumber,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("mobile-login", data: {'mobile_number': strMobileNumber})
        .then((response) async {
          AppSettingsHiveService.setLoggedIn(true);
          Constants.isLoggedIn = AppSettingsHiveService.getLoggedIn();
          print(response.data);
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
          print(finalResponse.message);
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postMobilereferLogin(
    strMobileNumber,
    strnmae,
    strrefereralcode,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await baseAPIManager2.dio
        .post(
          "login-with-referral",
          data: {
            'mobile': strMobileNumber,
            'name': strnmae,
            'referal_code': strrefereralcode,
          },
        )
        .then((response) async {
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          print(APIConfig.authToken);
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> lookitEmailSendOTP(strEmail) async {
    print(strEmail);
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("send-login-otp", data: {'email': strEmail})
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<bool> lookitMobileSendOTP(strMobileandemail) async {
    await appAPIManager.dio
        .post("send-login-email-mobile", data: {'login': strMobileandemail})
        .then((response) async {
          if (response.statusCode == 200) {
            return true;
          }
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
        });
    return false;
  }

  Future<bool> lookitemailverifySendOTP(
    String strMobileNumber,
    String otpnumber,
  ) async {
    print("its working1");
    return await appAPIManager.dio
        .post(
          "verify-login-email-mobile",
          data: {'login': strMobileNumber, 'otp': otpnumber},
        )
        .then((response) {
          print("its working2");
          return response.data['status'];
        })
        .onError((error, stackTrace) {
          print("its working3");
          return false;
        });
  }

  Future<CommonAPIResponse> lookitcreatechannel(FormData data) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("channel-create", data: data)
        .then((response) async {
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          print(APIConfig.authToken);
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = "login email successful";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> lookitmobileverifySendOTP(strMobileNumber) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("login-with-referral", data: {'mobile': strMobileNumber})
        .then((response) async {
          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          print(APIConfig.authToken);
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postUpdateDeviceInfo(
    strDeviceId,
    strFCMToken,
    strDeviceInfo,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post(
          "update-device-info",
          data: {
            'device_id': strDeviceId,
            'fcm_token': strFCMToken,
            'device_info': strDeviceInfo,
          },
        )
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postRegister(userInfo) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("calendar-register", data: userInfo)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postUpdateProfile(userInfo) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("calendar-editprofile", data: userInfo)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<ResultUserInfo> getAccessUserInfo() async {
    return await appAPIManager.dio
        .post("profile")
        .then((response) {
          return ResultUserInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          return ResultUserInfo(data: [], code: 500);
        });
  }

  Future<ReferralResponse> getuserReferlist() async {
    return await appAPIManager.dio
        .post("referrals")
        .then((response) {
          print(response.data);
          return ReferralResponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          return ReferralResponse();
        });
  }

  Future<bool> getTokenvalidation() async {
    return await appAPIManager.dio
        .get("")
        .then((response) {
          return response.data["valid"] == true;
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          return false;
        });
  }

  Future<ResultConnectedProfileList> getAccessConnectedProfileList() async {
    return await appAPIManager.dio
        .get("list-astro-profiles?user_id=" + Constants.strUserId)
        .then((response) {
          return ResultConnectedProfileList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultConnectedProfileList(
            status: false,
            data: [],
            message: errorResponse.message,
          );
        });
  }

  Future<ResultConnectedProfileInfo> createConnectedProfile(userInfo) async {
    return await appAPIManager.dio
        .post("create-astro-profile", data: userInfo)
        .then((response) async {
          return ResultConnectedProfileInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultConnectedProfileInfo(
            status: false,
            message: errorResponse.message,
            data: null,
          );
        });
  }

  Future<BaseResponse> updatedConnectedProfile(strId, userInfo) async {
    BaseResponse finalResponse = BaseResponse(status: true, message: "");
    await appAPIManager.dio
        .post("update-astro-profile/" + strId, data: userInfo)
        .then((response) async {
          finalResponse = BaseResponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatCodeError(error);
          finalResponse = errorResponse;
        });
    return Future.value(finalResponse);
  }

  Future<ResultConnectedProfileInfo> getAccessProfileById(strId) async {
    return await appAPIManager.dio
        .get("astro-profiles/" + strId)
        .then((response) {
          return ResultConnectedProfileInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultConnectedProfileInfo(
            status: false,
            message: errorResponse.message,
            data: null,
          );
        });
  }

  Future<ResultSpiritualMenuList> getAccessSpiritualMenuList() async {
    return await baseAPIManager.dio
        .get("spiritual-sections")
        .then((response) {
          return ResultSpiritualMenuList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultSpiritualMenuList(masterdat: []);
        });
  }

  Future<ResultSpiritualTypesList> getAccessSpiritualTypes(
    String strTypes,
  ) async {
    return await baseAPIManager.dio
        .get("spiritual-types/" + strTypes)
        .then((response) {
          return ResultSpiritualTypesList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultSpiritualTypesList(masterdat: []);
        });
  }

  Future<ResultSpiritualTypeDetailsList> getAccessSpiritualTypeDetails(
    String types,
  ) async {
    return await baseAPIManager.dio
        .get("spiritual-info/" + types)
        .then((response) {
          return ResultSpiritualTypeDetailsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultSpiritualTypeDetailsList(masterdat: []);
        });
  }

  Future<ResultSpiritualTypeDetailsList> getAccessSpiritualTypeDetailsById(
    String strId,
  ) async {
    return await baseAPIManager.dio
        .get("detail-info/" + strId)
        .then((response) {
          return ResultSpiritualTypeDetailsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultSpiritualTypeDetailsList(masterdat: []);
        });
  }

  Future<ResultScheduleList> getAccessScheduleList() async {
    return await baseAPIManager.dio
        .get("schedule-location")
        .then((response) {
          return ResultScheduleList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultScheduleList(masterdat: []);
        });
  }

  Future<ResultScheduleDetailsList> getAccessScheduleByLocations(
    String strLocation,
  ) async {
    return await baseAPIManager.dio
        .get("schedule-info/" + strLocation)
        .then((response) {
          return ResultScheduleDetailsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultScheduleDetailsList(masterdat: []);
        });
  }

  Future<ResultAssetsTypeList> getAccessGalleryTypes() async {
    return await baseAPIManager.dio
        .get("gallery-type-list")
        .then((response) {
          return ResultAssetsTypeList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsTypeList(masterdat: []);
        });
  }

  Future<ResultAssetsList> getAccessGalleryImages(
    int pageSize,
    int currentPage,
    String type,
  ) async {
    return await baseAPIManager.dio
        .get(
          "asset-gallery-images-by-type?per_page=" +
              pageSize.toString() +
              "&current_page=" +
              currentPage.toString() +
              "&name=" +
              type,
        )
        .then((response) {
          return ResultAssetsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsList(
            currentPage: null,
            data: [],
            firstPageUrl: '',
            from: '',
            lastPage: '',
            lastPageUrl: '',
            nextPageUrl: '',
            path: '',
            perPage: '',
            prevPageUrl: '',
            to: '',
            total: '',
          );
        });
  }

  Future<ResultAssetsTypeList> getAccessAudioTypes() async {
    return await baseAPIManager.dio
        .get("audio-type-list")
        .then((response) {
          return ResultAssetsTypeList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsTypeList(masterdat: []);
        });
  }

  Future<ResultAssetsList> getAccessAudios(
    int pageSize,
    int currentPage,
    String type,
  ) async {
    return await baseAPIManager.dio
        .get(
          "asset-audio-by-type?per_page=" +
              pageSize.toString() +
              "&current_page=" +
              currentPage.toString() +
              "&name=" +
              type,
        )
        .then((response) {
          return ResultAssetsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsList(
            currentPage: null,
            data: [],
            firstPageUrl: '',
            from: '',
            lastPage: '',
            lastPageUrl: '',
            nextPageUrl: '',
            path: '',
            perPage: '',
            prevPageUrl: '',
            to: '',
            total: '',
          );
        });
  }

  Future<ResultAssetsTypeList> getAccessVideoTypes() async {
    return await baseAPIManager.dio
        .get("video-type-list")
        .then((response) {
          return ResultAssetsTypeList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsTypeList(masterdat: []);
        });
  }

  Future<ResultAssetsList> getAccessVideoImages(
    int pageSize,
    int currentPage,
    String type,
  ) async {
    return await baseAPIManager.dio
        .get(
          "asset-video-by-type?per_page=" +
              pageSize.toString() +
              "&current_page=" +
              currentPage.toString() +
              "&name=" +
              type,
        )
        .then((response) {
          return ResultAssetsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsList(
            currentPage: null,
            data: [],
            firstPageUrl: '',
            from: '',
            lastPage: '',
            lastPageUrl: '',
            nextPageUrl: '',
            path: '',
            perPage: '',
            prevPageUrl: '',
            to: '',
            total: '',
          );
        });
  }

  Future<ResultServiceProviderInfo> getCheckProfileExist(
    strUserId,
    strType,
  ) async {
    return await appAPIManager.dio
        .get(
          "check-profile-exist",
          queryParameters: {'user_id': strUserId, 'type': strType},
        )
        .then((response) {
          return ResultServiceProviderInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceProviderInfo(
            status: false,
            message: errorResponse.message,
            data: null,
          );
        });
  }

  Future<ResultServiceProviderInfo> createServiceProfile(userInfo) async {
    return await appAPIManager.dio
        .post("create-service-profile", data: userInfo)
        .then((response) async {
          return ResultServiceProviderInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceProviderInfo(
            status: false,
            message: errorResponse.message,
            data: null,
          );
        });
  }

  Future<BaseResponse> updateServiceProfile(strId, userInfo) async {
    BaseResponse finalResponse = BaseResponse(status: true, message: "");
    await appAPIManager.dio
        .post("update-service-profile/" + strId, data: userInfo)
        .then((response) async {
          finalResponse = BaseResponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatCodeError(error);
          finalResponse = errorResponse;
        });
    return Future.value(finalResponse);
  }

  Future<ResultServiceProviderList> getAccessApprovedProfileList(
    String strType,
  ) async {
    return await appAPIManager.dio
        .get("service-profile-list/" + strType)
        .then((response) {
          return ResultServiceProviderList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceProviderList(
            status: false,
            message: errorResponse.message,
            data: [],
          );
        });
  }

  Future<ResultServiceProviderInfo> getAccessServiceProfileById(
    strProfileId,
  ) async {
    return await appAPIManager.dio
        .get("service-profile/" + strProfileId)
        .then((response) {
          return ResultServiceProviderInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceProviderInfo(
            status: false,
            message: errorResponse.message,
            data: null,
          );
        });
  }

  Future<BaseResponse> postBookService(bookingInfo) async {
    BaseResponse finalResponse = BaseResponse(status: true, message: "");
    await appAPIManager.dio
        .post("service/booking", data: bookingInfo)
        .then((response) async {
          finalResponse = BaseResponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatCodeError(error);
          finalResponse = errorResponse;
        });
    return Future.value(finalResponse);
  }

  Future<ResultServiceBookingHistoryInfo> getAccessServiceHistoryById(
    String id,
  ) async {
    return await appAPIManager.dio
        .get("service-history-by-id/${id}")
        .then((response) {
          return ResultServiceBookingHistoryInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceBookingHistoryInfo(
            status: false,
            message: '',
            data: null,
          );
        });
  }

  Future<ResultServiceBookingHistoryList> getAccessServiceHistoryByProvider(
    int pageSize,
    int currentPage,
    String profileId,
  ) async {
    return await appAPIManager.dio
        .get(
          "service-history-by-profile/${profileId}?pageSize=${pageSize}&currentPage=${currentPage}",
        )
        .then((response) {
          return ResultServiceBookingHistoryList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceBookingHistoryList(
            status: false,
            message: '',
            data: [],
          );
        });
  }

  Future<void> updateProfile(formData) async {
    return await appAPIManager.dio
        .post("updateProfile", data: formData)
        .then((response) {
          print(response.statusCode);
          print("profile updated");

          // return ResultUserInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          // return ResultUserInfo(data: [], code: 500);
        });
  }

  Future<BaseSimpleResponse> postAddArticle(formData) async {
    return await baseAPIManager.dio.post("upload-post", data: formData).then((
      response,
    ) {
      return BaseSimpleResponse.fromJson(response.data);
    });
  }

  Future<CommonAPIResponse> postarticleandupadte(formData) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(
      code: 500,
      message: "post uploaded failed",
    );
    return await appAPIManager.dio
        .post("store-new-post", data: formData)
        .then((response) {
          finalResponse.code = 200;
          finalResponse.message = "post uploaded successfully";
          return finalResponse;
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;

          return Future.value(finalResponse);
        });
  }

  Future<CommonAPIResponse> postupdatepost(formData) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(
      code: 500,
      message: "post uploaded failed",
    );
    return await appAPIManager.dio
        .post("post-store-video", data: formData)
        .then((response) {
          finalResponse.code = 200;
          finalResponse.message = "post uploaded successfully";
          return finalResponse;
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;

          return Future.value(finalResponse);
        });
  }

  Future<CommonAPIResponse> postupdatepollvote(formData) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(
      code: 500,
      message: "post uploaded failed",
    );
    return await appAPIManager.dio
        .post("polls-create", data: formData)
        .then((response) {
          finalResponse.code = 200;
          finalResponse.message = "post uploaded successfully";
          return finalResponse;
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;

          return Future.value(finalResponse);
        });
  }

  Future<ResultServiceBookingHistoryList> getAccessServiceHistoryByUser(
    int pageSize,
    int currentPage,
    String userId,
  ) async {
    return await appAPIManager.dio
        .get(
          "service-history-by-user/${userId}?pageSize=${pageSize}&currentPage=${currentPage}",
        )
        .then((response) {
          return ResultServiceBookingHistoryList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultServiceBookingHistoryList(
            status: false,
            message: '',
            data: [],
          );
        });
  }

  Future<CommonAPIResponse> getSendApplyForCreator(request) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(message: "", code: 200);
    await appAPIManager.dio
        .post("apply-for-creator", data: request)
        .then((response) async {
          finalResponse = CommonAPIResponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<ResultCommentsList> fetchPostComments(data) async {
    return await appAPIManager.dio
        .post("get-comments", data: data)
        .then((response) {
          return ResultCommentsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultCommentsList(code: 500, data: []);
        });
  }

  Future<CommonAPIResponse> postCommentForNews(data) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("new-comments", data: data)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postcontentreport({
    required String id,
    required String type,
    required String tile,
    required String content,
  }) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(
      code: 500,
      message: "Report Failed",
    );
    await appAPIManager.dio
        .post(
          "reports",
          data: {
            "post_id": id,
            "type": type,
            "message": content,
            "title": tile,
          },
        )
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "Report successfully";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<ResultLikeStatus> fetchNewsLikeStatus(data) async {
    return await appAPIManager.dio
        .post("post-likecheck", data: data)
        .then((response) {
          return ResultLikeStatus.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultLikeStatus(code: 500, data: "false");
        });
  }

  Future<void> fetchNewsviewStatus(String postid, String userid) async {
    return await baseAPIManager2.dio
        .get("add-view?user_id=$userid&post_id=$postid")
        .then((response) {
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  Future<void> fetcharticeliewStatus(String postid) async {
    // return await baseAPIManager2.dio
    return await appAPIManager.dio
        .get("add-View-post?id=$postid")
        .then((response) {
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  Future<void> updateviewsarticeviews(String postid) async {
    return
    //  await baseAPIManager2.dio
    await appAPIManager.dio
        .get("add-view-post-increase?post_id=$postid")
        .then((response) {
          print("viewsadded");
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  Future<void> updateviewspostviews(String postid) async {
    return await appAPIManager.dio
        .get("add-view-articles-increase?article_id=$postid")
        .then((response) {
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  Future<void> fetchpostviewStatus(String postid, String userid) async {
    return await baseAPIManager.dio
        .get("views-postupdate?user_id=$userid&post_id=$postid")
        .then((response) {
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  Future<void> fetchpostnewviewStatus(String postid) async {
    return await appAPIManager.dio
        .get("articlesviews/$postid/action")
        .then((response) {
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  Future<Map<String, dynamic>> fetchpostbackuplikes(data) async {
    return await appAPIManager.dio
        .post("get-User-Reactions", data: data)
        .then((response) {
          return (response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return (code: 500, data: "false");
        });
  }

  //   Future<Map<String, dynamic>> fetchpostbackuplikes() async {
  //   try {
  //     final response =
  //         await appAPIManager.dio.get("get-User-Reactions");

  //     return Map<String, dynamic>.from(response.data);

  //   } on DioException catch (e) {
  //     return {
  //       "success": false,
  //       "message": e.message ?? "API Error"
  //     };
  //   }
  // }

  Future<void> fetchNewssharecountadd(String postid) async {
    return await appAPIManager.dio
        .get("share-post?post_id=$postid")
        .then((value) {});
  }

  Future<void> fetchpostsharecountadd(String postid) async {
    return await appAPIManager.dio
        .get("share-post-image?post_id=$postid")
        .then((response) {});
  }

  Future<ResultLikeStatus> fetchpollsharecountadd(String postid) async {
    return await appAPIManager.dio
        .get("share-poll?id=$postid")
        .then((response) {
          return ResultLikeStatus.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultLikeStatus(code: 500, data: "false");
        });
  }

  Future<Likestatusmodal> fetcharticlesLikeStatus(
    String postid,
    String userid,
  ) async {
    return await baseAPIManager.dio
        .get("check-UserLike-Status?post_id=$postid&user_id=$userid")
        .then((response) {
          // print(response.statusCode);
          // print(response.data);
          return Likestatusmodal.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Likestatusmodal();
        });
  }

  Future<Likestatusmodal> fetchpostLikeStatus(
    String postid,
    String userid,
  ) async {
    return await baseAPIManager.dio
        .get("check-UserLike-Status-post?post_id=$postid&user_id=$userid")
        .then((response) {
          // print(response.statusCode);
          // print(response.data);
          return Likestatusmodal.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Likestatusmodal();
        });
  }

  Future<Likeresponse> postArticleLike(data) async {
    // return await baseAPIManager.dio
    print("jhhh");
    return await appAPIManager.dio
        .post("update-user-likes", data: data)
        .then((response) async {
          print(response);
          return Likeresponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatError(error);
          return Likeresponse();
        });
  }

  Future<Likeresponse> putpostLike(data) async {
    return await baseAPIManager.dio
        .post("article/react?", data: data)
        .then((response) async {
          return Likeresponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatError(error);
          return Likeresponse();
        });
  }

  Future<Likeresponse> putupdatelike(data) async {
    return await appAPIManager.dio
        .post("post-updates-Reaction", data: data)
        .then((response) async {
          print(response.data);
          return Likeresponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatError(error);
          return Likeresponse();
        });
  }

  Future<Likeresponse> putupdateloginlike(data) async {
    return await appAPIManager.dio
        .post("article/react", data: data)
        .then((response) async {
          print(response.data);
          return Likeresponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatError(error);
          return Likeresponse();
        });
  }

  Future<void> putupdatelogincomment(data) async {
    return await appAPIManager.dio
        .post("article/comment", data: data)
        .then((response) async {
          print(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatError(error);
        });
  }

  Future<Likeresponse> putarticlelike(data) async {
    // return await baseAPIManager.dio
    return await appAPIManager.dio
        .post("post-postActionReaction", data: data)
        .then((response) async {
          return Likeresponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatError(error);
          return Likeresponse();
        });
  }

  Future<CommonAPIResponse> postNewsLike(data) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("post-like", data: data)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<Rasipalandata> getAccessrasipalandailyapi(
    String duration,
    String date,
  ) async {
    return await baseAPIManager.dio
        .get("rasi-daily-date?duration=${duration}&date=${date}")
        .then((response) {
          print(response.data[0]);
          return Rasipalandata.fromJson(response.data[0]);
        })
        .onError((error, stackTrace) {
          // error as DioException;
          // errorResponse = formatError(error);
          return Rasipalandata(status: "500");
        });
  }

  Future<Weeklyrasipalanmodal> getAccessrasipalanweeklyapi(
    String rasiid,
    String date,
  ) async {
    return await baseAPIManager.dio
        .get("listWeekly?date=${date}&rasiId=${rasiid}")
        .then((response) {
          print(response.data);
          return Weeklyrasipalanmodal.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          // error as DioException;
          // errorResponse = formatError(error);
          return Weeklyrasipalanmodal.fromJson({});
        });
  }

  // Future<Monthlyrasipalanmodal> getAccessrasipalanmonthlyapi(
  //   String rasiid,
  //   String date,
  // ) async {
  //   return await baseAPIManager.dio
  //       .get("listmonthly?date=${date}&rasiId=${rasiid}")
  //       .then((response) {
  //     print(response.data);
  //     print("succ");
  //     return Monthlyrasipalanmodal.fromJson(response.data);
  //   }).onError((error, stackTrace) {
  //     print("failed");
  //     // error as DioException;
  //     // errorResponse = formatError(error);
  //     return null;
  //   });
  // }

  Future<Monthlyrasipalanmodal?> getAccessrasipalanmonthlyapi(
    String rasiid,
    String date,
  ) async {
    try {
      final response = await baseAPIManager.dio.get(
        "listmonthly?date=$date&rasiId=$rasiid",
      );

      print(response.data);
      print("succ");

      if (response.data == null || response.data is! Map<String, dynamic>) {
        return null;
      }

      return Monthlyrasipalanmodal.fromJson(response.data);
    } catch (e) {
      print("failed");
      print(e);
      return null;
    }
  }

  Future<YearlyRasiResponse> getAccessrasipalanyearlyapi(
    String rasiid,
    String date,
  ) async {
    return await baseAPIManager.dio
        .get("listyearlymobile?date=${date}&rasiId=${rasiid}")
        .then((response) {
          print(response.data);
          return YearlyRasiResponse.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return YearlyRasiResponse.fromJson({});
        });
  }

  Future<CommonAPIResponse> postNewsDislike(data) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post("post-unlike", data: data)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<ResultLikeDetailsStatus> postLikeDetails(linkDetails, postId) async {
    return await baseAPIManager.dio
        .post("update-like/$linkDetails/$postId")
        .then((response) {
          return ResultLikeDetailsStatus(code: '200', data: "true");
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultLikeDetailsStatus(code: '500', data: "false");
        });
  }

  Future<CommonAPIResponse> postBaseNewsLike(data) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await baseAPIManager.dio
        .post("postlikelike", data: data)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postBaseNewsDislike(data) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await baseAPIManager.dio
        .post("postlikedislike", data: data)
        .then((response) async {
          finalResponse.code = 200;
          finalResponse.message = "";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<List<ResContentCategory>> getAccessCalendarCategory() async {
    return await baseAPIManager.dio.get("calendarcategory").then((
      response,
    ) async {
      var result = response.data;
      if (result is List) {
        return List<ResContentCategory>.from(
          result.map((x) => ResContentCategory.fromJson(x)),
        );
      } else {
        var decodedData = json.decode(result);
        if (decodedData is List) {
          return List<ResContentCategory>.from(
            decodedData.map((x) => ResContentCategory.fromJson(x)),
          );
        }
      }
      return [];
    });
  }

  Future<ResultPostList> getAccessPostList(strUserId, strCategoryId) async {
    return await baseAPIManager.dio
        .get(
          "posts-for-category-calendar",
          queryParameters: {'user_id': strUserId, 'category_id': strCategoryId},
        )
        .then((response) async {
          return ResultPostList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultPostList(
            currentPage: 0,
            perPage: 0,
            total: 0,
            lastPage: 0,
            data: [],
          );
        });
  }

  Future<ResPost> getPostById(strId) async {
    return await baseAPIManager.dio
        .get("view-post/" + strId)
        .then((response) async {
          return ResPost.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResPost(
            submasteruser: Submasteruser(),
            category: ResContentSubCategory(),
          );
        });
  }

  Future<BaseResponse> postAddAssets(formData) async {
    return await baseAPIManager.dio
        .post("upload-assets-type", data: formData)
        .then((response) {
          return BaseResponse.fromJson(response.data);
        });
  }

  Future<ResultAssetsList> getAccessAssetListByUser(
    String strUserId,
    int pageSize,
    int currentPage,
    String type,
    String categoryId,
  ) async {
    return await baseAPIManager.dio
        .get(
          "list-assets-for-type-user-paginate-calendar",
          queryParameters: {
            'user_id': strUserId,
            'per_page': pageSize,
            'current_page': currentPage,
            'category_id': categoryId,
            'type': type,
          },
        )
        .then((response) {
          return ResultAssetsList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsList(
            currentPage: null,
            data: [],
            firstPageUrl: '',
            from: '',
            lastPage: '',
            lastPageUrl: '',
            nextPageUrl: '',
            path: '',
            perPage: '',
            prevPageUrl: '',
            to: '',
            total: '',
          );
        });
  }

  Future<ResultAssetsInfo> getAccessAssetDetails(String strId) async {
    return await baseAPIManager.dio
        .get("edit-asset/" + strId)
        .then((response) {
          return ResultAssetsInfo.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultAssetsInfo();
        });
  }

  Future<ResultInfoNotification> getAccessInfoNotification(strId) async {
    return await baseAPIManager.dio
        .get("notify-content/" + strId)
        .then((response) async {
          return ResultInfoNotification.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotification(
            notificationcontent: ResInfoNotification(
              id: "",
              notificationType: "",
              seoSlug: "",
              notificationTitle: "",
              notificationContent: "",
            ),
          );
        });
  }

  Future<ResultInfoNotificationList> getAccessInfoNotificationList() async {
    return await baseAPIManager.dio
        .get("list-notification")
        .then((response) async {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultInfoNotificationList> getAccessInfoParigarangalList() async {
    return await baseAPIManager.dio
        .get("list-parigarangal")
        .then((response) async {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultInfoNotificationList> getAccessInfoPalangalList() async {
    return await baseAPIManager.dio
        .get("list-palangal")
        .then((response) async {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultInfoNotificationList> getAccessWhatsappStatus(todayDate) async {
    return await baseAPIManager.dio
        .get("pick/whatsappstatus/" + todayDate)
        .then((response) async {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultInfoNotificationList> getAccessInfoTodaySpecialsList(
    todayDate,
  ) async {
    return await baseAPIManager.dio
        .get("list-today-specials/" + todayDate)
        .then((response) async {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultInfoNotificationList> getAccessInfoDailyRasiList(
    todayDate,
  ) async {
    return await baseAPIManager.dio
        .get("list-daily-rasi/" + todayDate)
        .then((response) async {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<ResultInfoVideos> getAccessVideosList() async {
    return await baseAPIManager.dio
        .get("list-videos")
        .then((response) async {
          return ResultInfoVideos.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoVideos(videos: []);
        });
  }

  Future<ResultInfoNotificationList> getAccessYoutubeVideoList(
    int currentPage,
  ) async {
    return await baseAPIManager.dio
        .get("list-youtube?pageSize=20&currentPage=" + currentPage.toString())
        .then((response) {
          return ResultInfoNotificationList.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return ResultInfoNotificationList(notificationcontent: []);
        });
  }

  Future<Sanimodel> getAccesssanipeyarchi() async {
    return await apImediManager.dio
        .get("sanipeyarchi.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> getAccessrasipalantype(String jsontype) async {
    print(jsontype);
    return await apImediManager.dio
        .get(jsontype)
        .then((response) {
          print("response");
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> getsanipeyarchirasi() async {
    return await apImediManager.dio
        .get("sanipeyarchirasi.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> getrasicommonpalan() async {
    return await apImediManager.dio
        .get("rasicommon.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> get18goddetails() async {
    return await apImediManager.dio
        .get("templelistmenus.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> getparigaram() async {
    return await apImediManager.dio
        .get("templeparigaram.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> get18god() async {
    return await apImediManager.dio
        .get("top18godcontent.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> gettopfestival() async {
    return await apImediManager.dio
        .get("topfestival.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> get18goddetailmenus() async {
    return await apImediManager.dio
        .get("top18godcontent.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> getrasieventsrules() async {
    return await apImediManager.dio
        .get("event.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Sanimodel> getluckyrasitemple() async {
    return await apImediManager.dio
        .get("luckyrasitemple.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<Eventresponse> getAccessevents() async {
    try {
      final response = await baseAPIManager.dio.get(
        "list-notification-paginate-for-type?pageSize=30&currentPage=1&notification_type=events",
      );

      return Eventresponse.fromJson(response.data);
    } on DioException catch (error) {
      errorResponse = formatError(error);
      throw Exception("Failed to fetch events: ${error.message}");
    }
  }

  Future<Sanimodel> getluckybirthtemple() async {
    return await apImediManager.dio
        .get("birthnumbertemple.json")
        .then((response) {
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  // Future<Sanimodel> getAccessmaincategory() async {
  //   return await apImediManager.dio.get("article.json").then((response) {
  //     print("response");
  //     return Sanimodel.fromJson(response.data);
  //   }).onError((error, stackTrace) {
  //     error as DioException;
  //     errorResponse = formatError(error);
  //     return Sanimodel.empty();
  //   });
  // }

  Future<Sanimodel> getAccessmaincategory() async {
    return await apImediManager.dio
        .get("article.json")
        .then((response) {
          print("response");
          return Sanimodel.fromJson(response.data);
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse = formatError(error);
          return Sanimodel.empty();
        });
  }

  Future<List<ResContentCategory>> getAccessCalendarCategories() async {
    return await baseAPIManager.dio.get("main-category").then((response) async {
      var result = response.data;
      if (result is List) {
        return List<ResContentCategory>.from(
          result.map((x) => ResContentCategory.fromJson(x)),
        );
      } else {
        var decodedData = json.decode(result);
        if (decodedData is List) {
          return List<ResContentCategory>.from(
            decodedData.map((x) => ResContentCategory.fromJson(x)),
          );
        }
      }
      return [];
    });
  }

  Future<List<ResContentSubCategory>> getAccessCalendarsubCategories(
    String cateory,
  ) async {
    return await baseAPIManager.dio.get("list-sub-category/$cateory").then((
      response,
    ) async {
      var result = response.data;
      if (result is List) {
        return List<ResContentSubCategory>.from(
          result.map((x) => ResContentSubCategory.fromJson(x)),
        );
      } else {
        var decodedData = json.decode(result);
        if (decodedData is List) {
          return List<ResContentSubCategory>.from(
            decodedData.map((x) => ResContentSubCategory.fromJson(x)),
          );
        }
      }
      return [];
    });
  }

  Future<HomePageResponse> getAccessmainhomecategory() async {
    try {
      final response = await baseAPIManager2.dio.get("user/home-posts");
      return HomePageResponse.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return HomePageResponse(trendingposts: [], homepageposts: []);
    }
  }

  Future<HomePagearticle> getAccessmainhomeposts() async {
    try {
      final response = await baseAPIManager2.dio.get("user/mainhomepost");
      // print("homepage article response");
      // print(response.data);

      return HomePagearticle.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return HomePagearticle(
        banners: [],
        trendingposts: [],
        homepageposts: Homerespose(homepageposts: <String, List<ResPost>>{}),
      );
    }
  }

  Future<Sufflehomenews> getAccessmainhomenews(
    String id,
    String perpage,
    String currentpage,
  ) async {
    print("Sufflenewsapi");
    try {
      // final response = await appAPIManager.dio
      //     .get("get-post-by-id?id=$id&page=$currentpage&perpage=$perpage");
      // print(response.data);

      final response = await appAPIManager.dio.get(
        "homepage?page=$currentpage&perpage=$perpage&category_id=$id",
      );
      print(response.data);

      return Sufflehomenews.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error);
      } else {
        print("Unexpected error: $error");
      }

      return Sufflehomenews();
    }
  }

  Future<Sufflehomenews> getAccesscreatercontent(
    String id,
    String perpage,
    String currentpage,
  ) async {
    print("creatercontentapi");
    try {
      // final response = await appAPIManager.dio
      //     .get("get-post-by-id?id=$id&page=$currentpage&perpage=$perpage");
      // print(response.data);

      final response = await appAPIManager.dio.get(
        "post-Status?status=$id&page=$currentpage&perpage=$perpage",
      );
      print(response.data);

      return Sufflehomenews.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error);
      } else {
        print("Unexpected error: $error");
      }

      return Sufflehomenews();
    }
  }

  Future<TrendinghomeArticle> getAccessmainhomearticle(
    String id,
    String perpage,
    String currentpage,
  ) async {
    print("Articleapi");
    try {
      // final response = await baseAPIManager2.dio
      //     .get("user/getPostsByID?id=$id&page=$currentpage&perpage=$perpage");
      final response = await appAPIManager.dio.get(
        "all-Posts?page=${currentpage}&perpage=${perpage}&category_id=${id}",
      );
      // print("homepage article response");
      // print(response.data);

      return TrendinghomeArticle.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return TrendinghomeArticle();
    }
  }

  Future<SpotlightArticle> getAccessSpotlightartilce(
    String perpage,
    String currentpage,
  ) async {
    print("Spotlightapi");
    try {
      final response = await appAPIManager.dio.get(
        "spotlight-posts?page=$currentpage&perpage=$perpage",
      );

      return SpotlightArticle.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return SpotlightArticle();
    }
  }

  Future<SpotlightArticle> getAccessEntertainmentartilce(
    String perpage,
    String currentpage,
  ) async {
    print("Entertainmentapi");
    try {
      final response = await appAPIManager.dio.get(
        "entertainment-posts?page=$currentpage&perpage=$perpage",
      );

      return SpotlightArticle.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return SpotlightArticle();
    }
  }

  Future<List<Sufflenews>> getAccessrelatedarticles(String articleid) async {
    print("Entertainmentapi");
    try {
      final response = await appAPIManager.dio.get(
        "post-related?post_id=$articleid",
      );

      final data = response.data["related_posts"];

      if (data == null || data is! List) {
        return [];
      }

      return data
          .map<Sufflenews>(
            (e) => Sufflenews.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return ([]);
    }
  }

  Future<DashboardData> getAccessDashboardapi() async {
    print("Dashboardapi");
    try {
      final response = await appAPIManager.dio.get("channel-Profile");
      final data = response.data["data"];
      return DashboardData.fromJson(data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }
      return DashboardData();
    }
  }

  Future<BreakingNews> getAccessBreakingNews(
    String perpage,
    String currentpage,
  ) async {
    print("Breaking-Newsapi");
    try {
      final response = await appAPIManager.dio.get(
        "getBreaking-News?page=$currentpage&perpage=$perpage",
      );
      print(response.data);
      return BreakingNews.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return BreakingNews();
    }
  }

  // Future<List<PollModel>> getAccesspollquestion(
  //     String perpage, String currentpage) async {
  //   print("Poll-Question-API");
  //   try {
  //     final response = await appAPIManager.dio
  //         .get("polls-list?page=$currentpage&perpage=$perpage");

  //     print(response.data);

  //     if (response.statusCode == 200 && response.data["success"] == true) {
  //       return (response.data["data"] as List)
  //           .map((e) => PollModel.fromJson(Map<String, dynamic>.from(e)))
  //           .toList();
  //     }
  //   } catch (error, stackTrace) {
  //     if (error is DioException) {
  //       errorResponse = formatError(error);
  //     } else {
  //       print("Unexpected error: $error");
  //     }
  //     return [];
  //   }
  // }

  Future<List<PollModel>> getAccesspollquestion(
    String perpage,
    String currentpage,
  ) async {
    try {
      final response = await appAPIManager.dio.get(
        "polls-list?page=$currentpage&perpage=$perpage",
      );

      print(response.data);

      if (response.statusCode == 200 && response.data["success"] == true) {
        return (response.data["data"] as List<dynamic>)
            .map<PollModel>(
              (e) => PollModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList();
      }

      return [];
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return [];
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return [];
    }
  }

  Future<PollModel> getAccesspollbyslug(String slug) async {
    try {
      final response = await appAPIManager.dio.get(
        "get-poll-by-slug?seo_slug=$slug",
      );
      print(response.data);
      print(response.data["data"]);
      if (response.statusCode == 200 && response.data["success"] == true) {
        return PollModel.fromJson(response.data["data"]);
      }
      return PollModel();
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return PollModel();
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return PollModel();
    }
  }

  Future<PollModel> getAccesspollbyid(String pollid) async {
    try {
      final response = await appAPIManager.dio.get(
        "get-Poll-ById?poll_id=$pollid",
      );
      print(response.data);
      print(response.data["data"]);
      if (response.statusCode == 200 && response.data["success"] == true) {
        return PollModel.fromJson(response.data["data"]);
      }
      return PollModel();
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return PollModel();
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return PollModel();
    }
  }

  Future<Sufflenews> getAccessarticlebyslug(String slug) async {
    try {
      final response = await appAPIManager.dio.get(
        "post/seo_slug?seo_slug=$slug",
      );
      print(response.data);
      print(response.data["data"]);
      if (response.statusCode == 200 && response.data["success"] == true) {
        return Sufflenews.fromJson(response.data["data"]);
      }
      return Sufflenews();
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return Sufflenews();
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return Sufflenews();
    }
  }

  Future<Sufflenews> getAccessarticlebyid(String articleid) async {
    try {
      final response = await appAPIManager.dio.get(
        "post-getPostById?post_id=$articleid",
      );
      print(response.data);
      print(response.data["data"]);
      if (response.statusCode == 200 && response.data["success"] == true) {
        return Sufflenews.fromJson(response.data["data"]);
      }
      return Sufflenews();
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return Sufflenews();
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return Sufflenews();
    }
  }

  Future<Sufflenews> getAccesspostbyslug(String slug) async {
    try {
      final response = await appAPIManager.dio.get(
        "update-post/seo_slug?seo_slug=$slug",
      );
      print(response.data);
      print(response.data["data"]);
      if (response.statusCode == 200 && response.data["success"] == true) {
        return Sufflenews.fromJson(response.data["data"]);
      }
      return Sufflenews();
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return Sufflenews();
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return Sufflenews();
    }
  }

  Future<Sufflenews> getAccesspostbyid(String postid) async {
    try {
      final response = await appAPIManager.dio.get(
        "update-getUpdateById?id=$postid",
      );
      print(response.data);
      print(response.data["data"]);
      if (response.statusCode == 200 && response.data["success"] == true) {
        return Sufflenews.fromJson(response.data["data"]);
      }
      return Sufflenews();
    } on DioException catch (error) {
      errorResponse = formatError(error);
      debugPrint(error.toString());
      return Sufflenews();
    } catch (error) {
      debugPrint("Unexpected error: $error");
      return Sufflenews();
    }
  }

  Future<PollVoteResponse?> castVote(Map<String, dynamic> data) async {
    try {
      final response = await appAPIManager.dio.post("polls-vote", data: data);
      if (response.statusCode == 200) {
        return PollVoteResponse.fromJson(response.data);
      }
    } catch (e) {
      debugPrint("Cast Vote Error: $e");
    }

    return null;
  }

  Future<PollVotechangeResponse?> castchangeVote(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await appAPIManager.dio.post(
        "polls-vote-chnage",
        data: data,
      );
      print(response.data);
      if (response.statusCode == 200) {
        return PollVotechangeResponse.fromJson(response.data);
      }
    } catch (e) {
      debugPrint("Cast Vote Error: $e");
    }

    return null;
  }

  Future<List<Articlecategories>> getnewmaincategory() async {
    print("Main Category api");
    try {
      final response = await appAPIManager.dio.get("list-Main-Category-c");
      print(response.data);
      final data = response.data["data"];
      if (data == null || data is! List) {
        return [];
      }

      return data
          .map<Articlecategories>(
            (e) => Articlecategories.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error);
      } else {
        print("Unexpected error: $error");
      }
      return [];
    }
  }

  Future<PollListModel> getchannelpollslist() async {
    print("Channelpols api");
    try {
      final response = await appAPIManager.dio.get("polls-list-token");
      print(response.data);

      return PollListModel.fromJson(response.data);
    } catch (error, stackTrace) {
      return PollListModel();
    }
  }

  Future<List<Articlecategories>> getnewsubcategory(String categoryid) async {
    print("Sub Category api");
    try {
      final response = await appAPIManager.dio.get(
        "list-sub-Category-c?parent_id=$categoryid",
      );
      print(response.data);
      final data = response.data["data"];
      if (data == null || data is! List) {
        return [];
      }

      return data
          .map<Articlecategories>(
            (e) => Articlecategories.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error);
      } else {
        print("Unexpected error: $error");
      }

      return [];
    }
  }

  Future<void> followApi(String userid, String channnelid) async {
    // print("Breaking-Newsapi");
    // try {
    //   final response = await appAPIManager.dio
    //       .get("getBreaking-News?page=$currentpage&perpage=$perpage");

    //   return SpotlightArticle.fromJson(response.data);
    // } catch (error, stackTrace) {
    //   if (error is DioException) {
    //     errorResponse = formatError(error); // your custom error formatter
    //   } else {
    //     print("Unexpected error: $error");
    //   }

    //   // return empty response on failure
    //   return SpotlightArticle();
    // }
  }

  Future<void> unfollowApi(String userid, String channnelid) async {
    // print("Breaking-Newsapi");
    // try {
    //   final response = await appAPIManager.dio
    //       .get("getBreaking-News?page=$currentpage&perpage=$perpage");

    //   return SpotlightArticle.fromJson(response.data);
    // } catch (error, stackTrace) {
    //   if (error is DioException) {
    //     errorResponse = formatError(error); // your custom error formatter
    //   } else {
    //     print("Unexpected error: $error");
    //   }

    //   // return empty response on failure
    //   return SpotlightArticle();
    // }
  }

  Future<void> getFollowingListApi(String userid) async {
    // print("Breaking-Newsapi");
    // try {
    //   final response = await appAPIManager.dio
    //       .get("getBreaking-News?page=$currentpage&perpage=$perpage");

    //   return SpotlightArticle.fromJson(response.data);
    // } catch (error, stackTrace) {
    //   if (error is DioException) {
    //     errorResponse = formatError(error); // your custom error formatter
    //   } else {
    //     print("Unexpected error: $error");
    //   }

    //   // return empty response on failure
    //   return SpotlightArticle();
    // }
  }

  Future<Trendinghomeupdates> getAccessmainhomeupdates(
    String perpage,
    String currentpage,
  ) async {
    // const String apiUrl = 'https://tnreaders.in/api/';
    // final uri = '${apiUrl}';
    print("updatesapi");
    try {
      final response = await appAPIManager.dio.get(
        "updates?perpage=${perpage}&page=$currentpage",
      );
      // print("homepage article response");
      // print(response.data);

      return Trendinghomeupdates.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return Trendinghomeupdates();
    }
  }

  //   Future<HomePagearticle> getAccessmainhomeposts() async {
  //   try {
  //     final response =
  //         await baseAPIManager2.dio.get("user/mainhomepost");

  //     print("homepage article response");
  //     print(response.data);

  //     // ✅ SAFETY CHECK — only parse JSON maps
  //     if (response.data is Map<String, dynamic>) {
  //       return HomePagearticle.fromJson(
  //           response.data as Map<String, dynamic>);
  //     }

  //     // ❌ Not JSON (HTML / text)
  //     print("❌ Invalid response format (not JSON)");
  //     return HomePagearticle.empty();

  //   } on DioException catch (error) {
  //     // ✅ NEVER let formatError crash the app

  //     print("API error: $errorResponse");
  //     return HomePagearticle.empty();

  //   } catch (error, stackTrace) {
  //     print("Unexpected error: $error");
  //     print(stackTrace);
  //     return HomePagearticle.empty();
  //   }
  // }

  Future<TrendingVideoResponse> getAccesstopvideos() async {
    try {
      final response = await baseAPIManager2.dio.get("user/all-video-posts");
      return TrendingVideoResponse.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return TrendingVideoResponse.fromJson({});
    }
  }

  Future<Categoryvideomodal> getAccesscategorybyvideos(
    String categoryname,
  ) async {
    try {
      final response = await baseAPIManager2.dio.get(
        "user/pagenationPostsbytypeBk?category=${categoryname}&currentPage=1&postsPerPage=6&ctype=video",
      );
      return Categoryvideomodal.fromJson(response.data);
    } catch (error, stackTracer) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return Categoryvideomodal(current_page: 0, data: []);
    }
  }

  Future<Categoryvideomodal> getAccesscategorybyshorts(
    String categoryname,
  ) async {
    try {
      final response = await baseAPIManager2.dio.get(
        "user/pagenationPostsbytypeBk?category=${categoryname}&currentPage=1&postsPerPage=6&ctype=shorts",
      );
      return Categoryvideomodal.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      return Categoryvideomodal(current_page: 0, data: []);
    }
  }

  Future<Categoryvideomodal> getAccesscategorybyvideosbyid(
    String categoryname,
  ) async {
    try {
      final response = await baseAPIManager2.dio.get(
        "user/pagenationPostsByParentIDBK?currentPage=1&postsPerPage=6&parent_id=${categoryname}&ctype=video",
      );
      return Categoryvideomodal.fromJson(response.data);
    } catch (error, stackTracer) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      // return empty response on failure
      return Categoryvideomodal(current_page: 0, data: []);
    }
  }

  Future<Categoryvideomodal> getAccesscategorybyshortsbyid(
    String categoryname,
  ) async {
    try {
      final response = await baseAPIManager2.dio.get(
        "user/pagenationPostsByParentIDBK?currentPage=1&postsPerPage=6&parent_id=${categoryname}&ctype=shorts",
      );
      return Categoryvideomodal.fromJson(response.data);
    } catch (error, stackTrace) {
      if (error is DioException) {
        errorResponse = formatError(error); // your custom error formatter
      } else {
        print("Unexpected error: $error");
      }

      return Categoryvideomodal(current_page: 0, data: []);
    }
  }

  Future<Categorybanner> getAccesscategorybanner(String category) async {
    try {
      final response = await baseAPIManager.dio.get(
        "banners-mobile?category_id=$category&count=3",
      );
      // print(response.data);
      return Categorybanner.fromJson(response.data);
    } catch (e, stack) {
      debugPrint("📌 API Error: $e");
      debugPrint("📌 StackTrace: $stack");

      return Categorybanner(status: false, banner: []);
    }
  }

  Future<CommonAPIResponse> postMobilegooglelogin(
    strtoken,
    strDeviceId,
    strFCMToken,
    strDeviceInfo,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post(
          "googleLoginAndroid",
          data: {
            'google_auth_token': strtoken,
            'device_id': strDeviceId,
            'fcm_token': strFCMToken,
          },
        )
        .then((response) async {
          print("google login response");
          print(response.data);

          await PreferenceManager.setPrefString(
            PreferenceManager.PREF_TOKEN,
            response.data["token"],
          );
          APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          print(APIConfig.authToken);
          finalResponse.code = 200;
          finalResponse.message = "Login successful";
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<CommonAPIResponse> postMobilehomelogin(
    strMobileNumber,
    strDeviceId,
    strFCMToken,
  ) async {
    CommonAPIResponse finalResponse = CommonAPIResponse(code: 500, message: "");
    await appAPIManager.dio
        .post(
          "loginnew",
          data: {
            'logincredentials': strMobileNumber,
            'device_id': strDeviceId,
            'fcm_token': strFCMToken,
          },
        )
        .then((response) async {
          print("google login response");
          print(response.data);

          // await PreferenceManager.setPrefString(
          //     PreferenceManager.PREF_TOKEN, response.data["token"]);
          // APIConfig.authToken = await PreferenceManager.getPrefAccessToken();
          finalResponse.code = 200;
          finalResponse.message = response.data["message"];
        })
        .onError((error, stackTrace) {
          error as DioException;
          errorResponse1 = formatCodeError(error);
          finalResponse = errorResponse1;
        });
    return Future.value(finalResponse);
  }

  Future<dynamic> getCreatorSummary() async {
    try {
      final response = await appAPIManager.dio.get("creator-Summary");

      print("Creator Summary Response:");
      print(response.data);

      return response.data;
    } catch (e) {
      print("Creator Summary API Error: $e");
      rethrow;
    }
  }

  // Future<Map<String, dynamic>> verifyIdentity({
  //   required String token,
  //   required String name,
  //   required String dob,
  //   required String aadharCardNumber,
  // }) async {
  //   final response = await http.post(
  //     Uri.parse('https://users.mpdatahub.com/api/identity'),
  //     headers: {
  //       'Accept': 'application/json',
  //       'Content-Type': 'application/json',
  //       'Authorization': 'Bearer $token',
  //     },
  //     body: jsonEncode({
  //       'name': name,
  //       'dob': dob,
  //       'aadhar_card_number': aadharCardNumber,
  //     }),
  //   );

  //   final decoded = jsonDecode(response.body);

  //   if (response.statusCode >= 200 &&
  //       response.statusCode < 300 &&
  //       decoded is Map &&
  //       decoded['success'] != false) {
  //     return Map<String, dynamic>.from(decoded);
  //   }

  //   throw Exception(
  //     decoded is Map
  //         ? decoded['message'] ?? 'Identity verification failed'
  //         : 'Identity verification failed',
  //   );
  // }

  Future<Map<String, dynamic>> verifyIdentity({
    required String token,
    required String name,
    required String dob,
    required String aadharCardNumber,
  }) async {
    final response = await http.post(
      Uri.parse('https://users.mpdatahub.com/api/identity'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'name': name,
        'dob': dob,
        'aadhar_card_number': aadharCardNumber,
      }),
    );

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid response from identity server '
        '(${response.statusCode}).',
      );
    }

    final message = decoded is Map ? decoded['message']?.toString() : null;

    debugPrint('Identity API status: ${response.statusCode}');
    debugPrint('Identity API message: $message');

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded is Map &&
        decoded['success'] != false) {
      return Map<String, dynamic>.from(decoded);
    }

    throw Exception(message ?? 'Identity verification failed.');
  }

  Future<Map<String, dynamic>> savePayoutAccount({
    required String token,
    required String payoutType,
    required String accountHolderName,
    String? accountNumber,
    String? ifscCode,
    String? upiId,
  }) async {
    final Map<String, dynamic> body = {
      'payout_type': payoutType,
      'account_holder_name': accountHolderName.trim(),
    };

    if (payoutType == 'bank') {
      body['account_number'] = accountNumber?.trim();
      body['ifsc_code'] = ifscCode?.trim().toUpperCase();
    } else if (payoutType == 'upi') {
      body['upi_id'] = upiId?.trim();
    }

    final response = await http.post(
      Uri.parse('https://users.mpdatahub.com/api/payout-account'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid payout API response (${response.statusCode}).');
    }

    debugPrint('Payout API status: ${response.statusCode}');
    debugPrint(
      'Payout API message: '
      '${decoded is Map ? decoded['message'] : 'Invalid response'}',
    );

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded is Map &&
        decoded['success'] != false) {
      return Map<String, dynamic>.from(decoded);
    }

    throw Exception(
      decoded is Map
          ? decoded['message']?.toString() ?? 'Failed to save payout details.'
          : 'Failed to save payout details.',
    );
  }

  Future<Map<String, dynamic>> storeCreditsPremium({
    required String token,
    required int month,
  }) async {
    final response = await http.post(
      Uri.parse('https://users.mpdatahub.com/api/store-credits-premium'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'month': month}),
    );

    debugPrint('Premium API status: ${response.statusCode}');
    debugPrint('Premium API response: ${response.body}');

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid premium API response.');
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        decoded['success'] != false) {
      return decoded;
    }

    throw Exception(
      decoded['message']?.toString() ?? 'Premium redemption failed.',
    );
  }

  // // TEMPORARY: Retrieve Bearer token for backend testing.
  // Future<void> printAccessToken() async {
  //   try {
  //     final String token = await PreferenceManager.getPrefAccessToken();

  //     if (token.isEmpty) {
  //       debugPrint('Token not found. Please login again.');
  //       return;
  //     }

  //     debugPrint('========== ACCESS TOKEN ==========');
  //     debugPrint('Bearer Token: $token');
  //     debugPrint('==================================');
  //   } catch (e) {
  //     debugPrint('Error retrieving access token: $e');
  //   }
  // }

  Future<Map<String, dynamic>> getPremiumStatus() async {
    debugPrint('🔥 PREMIUM PROVIDER METHOD CALLED');
    try {
      // Get saved login token
      final String token = await PreferenceManager.getPrefAccessToken();

      if (token.isEmpty) {
        throw Exception('Token not found. Please login again.');
      }

      final response = await Dio().get(
        'https://users.mpdatahub.com/api/premium-status',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      debugPrint('Premium Status API: ${response.statusCode}');
      debugPrint('Premium Status Response: ${response.data}');

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      final data = e.response?.data;

      debugPrint('Premium Status API Error: ${e.message}');
      debugPrint('Premium Status Error Response: $data');

      throw Exception(
        data is Map
            ? data['message'] ?? 'Unable to fetch Premium status'
            : 'Unable to fetch Premium status',
      );
    } catch (e) {
      debugPrint('Premium Status Error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getMyPostsArticles() async {
    try {
      // Get saved login token
      final String token = await PreferenceManager.getPrefAccessToken();

      if (token.isEmpty) {
        throw Exception('Token not found. Please login again.');
      }

      final response = await Dio().get(
        'https://users.mpdatahub.com/api/my-posts-articles',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      final data = e.response?.data;

      throw Exception(
        data is Map
            ? data['message'] ?? 'Unable to fetch your posts'
            : 'Unable to fetch your posts',
      );
    }
  }
}

//   Future<HomePageResponse> getAccessmainhomecategory() async {
//     // Dio dio = Dio(); https://tnreaders.in/api/
//     return await baseAPIManager2.dio
//         .get("user/home-posts")
//         .then((response) async {
//       print("function trigeerd");
//       print(response.data);

//       return HomePageResponse.fromJson(response.data);
//     }).onError((error, stackTrace) {
//       error as DioException;
//       errorResponse = formatError(error);
//       return HomePageResponse(trendingposts: [], homepageposts: []);
//     });
//   }
// }
