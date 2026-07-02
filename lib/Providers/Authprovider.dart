import 'package:flutter/material.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Userhiveservice.dart';
import 'package:makkalcalendar/hive/user_profile_model.dart';
import 'package:makkalcalendar/models/home/Referralresponse.dart';
import 'package:vibration/vibration.dart';

class fetchAuthprovider extends ChangeNotifier {
  /// =====================================================
  /// PROFILE   — unchanged, keep as-is
  /// =====================================================

  bool ProfileLoading = false;
  bool Profilefetching = false;

  Future<void> fetchProfile() async {
    if (ProfileLoading) return;

    ProfileLoading = true;
    notifyListeners();

    print("profile fetcjhing");

    try {
      final response = await APIServices().getAccessUserInfo();

      if (response.code != 200) {
        Vibration.vibrate();
        Profilefetching = false;
        return;
      }

      Constants.userInfo = response.data[0];
      final u = Constants.userInfo;

      await PreferenceManager.updateUserInfo(
        formatResponseData(u.id.toString()),
        formatResponseData(u.name.toString()),
        formatResponseData(u.mobile.toString()),
        formatResponseData(u.email.toString()),
        formatResponseData(u.dob.toString()),
        formatResponseData(u.referalCode.toString()),
        formatResponseData(u.couponExist.toString()),
        formatResponseData(u.userRights.toString()),
        formatResponseData(u.contentRequest.toString()),
        formatResponseData(u.userRole.toString()),
        formatResponseData(u.profileImage.toString()),
        formatResponseData(u.gender.toString()),
        formatResponseData(u.marriagestatus.toString()),
        formatResponseData(u.district.toString()),
        formatResponseData(u.city.toString()),
        formatResponseData(u.rasi.toString()),
        formatResponseData(u.natchathiram.toString()),
        formatResponseData(u.isCreater.toString()),
      );

      final userModel = UserProfileModel.fromApi(u);
      await UserHiveService.saveUser(userModel);
      await AppSettingsHiveService.setLoggedIn(true);
      await PreferenceManager.getUserInfo();
      await UserHiveService.getUser();
      Constants.isLoggedIn = AppSettingsHiveService.getLoggedIn();

      Profilefetching = false;
    } catch (e) {
      debugPrint(e.toString());
    }

    ProfileLoading = false;
    notifyListeners();
  }

  Future<void> refreshfetchProfile() async {
    await fetchProfile();
  }

  Future<void> clearUser() async {
    await UserHiveService.clearUser();
    await PreferenceManager.clearUserInfo();
    AppSettingsHiveService.setLoggedIn(false);
    notifyListeners();
  }

  ////================================================//////
  ////                 REFERRAL                       //////
  ////================================================//////

  bool referralLoading = false;

  List<ReferralUser> ReferralUserList = [];

  Future<void> fetchreferrals() async {
    if (referralLoading) return;

    referralLoading = true;
    notifyListeners();

    try {
      final response = await APIServices().getuserReferlist();

      if (response.code != 200) {
        Vibration.vibrate();
        referralLoading = false;
        return;
      }

      ReferralUserList = response.data!;
      print(ReferralUserList.length);

      referralLoading = false;
    } catch (e) {
      debugPrint(e.toString());
    }

    referralLoading = false;
    notifyListeners();
  }
}
