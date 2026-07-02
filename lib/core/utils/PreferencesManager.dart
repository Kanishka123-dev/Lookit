import 'package:hive_flutter/adapters.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'Constants.dart';

class PreferenceManager {
  PreferenceManager._();

  static Future<SharedPreferences> sharedPref = SharedPreferences.getInstance();

  static var PREF_INTRO = "pref_intro";
  static var PREF_TOKEN = "pref_token";
  static var PREF_USERID = "pref_userid";
  static var PREF_USERNAME = "pref_username";
  static var PREF_MOBILENUMBER = "pref_mobilenumber";
  static var PREF_EMAILADDRESS = "pref_emailaddress";
  static var PREF_DOB = "pref_dob";
  static var PREF_GENDER = "pref_gender";
  static var PREF_MARRIAGE = "pref_mrg";
  static var PREF_DISTRICT = "pref_dist";
  static var PREF_CITY = "pref_city";
  static var PREF_RASI = "pref_rasi";
  static var PREF_NATCHTHIRA = "pref_natchathira";
  static var PREF_REFERAL_CODE = "pref_referal_code";
  static var PREF_COUPON_EXIST = "pref_coupon_exist";
  static var PREF_USER_RIGHT = "pref_user_right";
  static var PREF_CONTENT_REQUEST = "pref_content_request";
  static var PREF_ROLE_ID = "pref_role_id";
  static var PREF_IMAGE = "pref_image";
  static var PREF_PUSH_NOTIFICATION = "pref_push_notification";
  static var PREF_FCM_TOKEN = "pref_fcm_token";
  static var PREF_ONBOARD = "pref_onboard";
  static var PREF_Onswipe = "pref_onswipe";
  static var PREF_fcmregisterd = "pref_fcmregister";
  static var PREF_ISCREATOR = "pref_iscreator";

  static var PREF_NOTIFICATION_TYPE = "notification_type";
  static var PREF_NOTIFICATION_TYPE_ID = "notification_type_id";
  static var PREF_NOTIFICATION_IMAGE = "notification_image";
  static var PREF_NOTIFICATION_CONTENT = "notification_content";

  static var PREF_SPENDHOURS = "spendhours";

  static getPrefString(String key, String defaultValue) async {
    SharedPreferences prefs = await sharedPref;
    var value = prefs.getString(key);
    if (value == null) {
      return defaultValue;
    } else {
      return value;
    }
  }

  static setPrefString(String key, String value) async {
    SharedPreferences prefs = await sharedPref;
    prefs.setString(key, value);
  }

  static setPrefboolean(String key, bool value) async {
    SharedPreferences prefs = await sharedPref;
    prefs.setBool(key, value);
  }

  static getPrefAccessToken() async {
    SharedPreferences prefs = await sharedPref;
    var value = prefs.getString(PREF_TOKEN);
    if (value == null || value == "") {
      return "";
    } else {
      return "Bearer $value";
    }
  }

  static getonboarding(String valuename) async {
    SharedPreferences prefs = await sharedPref;
    var value = prefs.getBool(valuename);
    if (value == null || value == "") {
      return false;
    } else {
      return value;
    }
  }

  static proceedLogout() async {
    SharedPreferences prefs = await sharedPref;
    prefs.setString(PREF_TOKEN, "");
  }

  static getUserInfo() async {
    SharedPreferences prefs = await sharedPref;

    Constants.strUserToken = prefs.getString(PREF_TOKEN) ?? "";
    if (Constants.strUserToken != "") {
      Constants.strUserId = prefs.getString(PREF_USERID) ?? "";
      Constants.strUserName = prefs.getString(PREF_USERNAME) ?? "";
      Constants.strMobileNumber = prefs.getString(PREF_MOBILENUMBER) ?? "";
      Constants.strEmailAddress = prefs.getString(PREF_EMAILADDRESS) ?? "";
      Constants.strDOB = prefs.getString(PREF_DOB) ?? "";
      Constants.strgender = prefs.getString(PREF_GENDER) ?? "";
      Constants.strmarriage = prefs.getString(PREF_MARRIAGE) ?? "";
      Constants.strdist = prefs.getString(PREF_DISTRICT) ?? "";
      Constants.strcity = prefs.getString(PREF_CITY) ?? "";
      Constants.strrasi = prefs.getString(PREF_RASI) ?? "";
      Constants.strnatchthira = prefs.getString(PREF_NATCHTHIRA) ?? "";
      Constants.strReferralCode = prefs.getString(PREF_REFERAL_CODE) ?? "";
      Constants.strCouponExist = prefs.getString(PREF_COUPON_EXIST) ?? "";
      Constants.strUserRights = prefs.getString(PREF_USER_RIGHT) ?? "";
      Constants.strContentRequest = prefs.getString(PREF_CONTENT_REQUEST) ?? "";
      Constants.strRoleId = prefs.getString(PREF_ROLE_ID) ?? "";
      Constants.strprofileicon = prefs.getString(PREF_IMAGE) ?? "";
      Constants.striscreator = prefs.getString(PREF_ISCREATOR) ?? "";
    }
  }

  static clearUserInfo() async {
    final box = Hive.box('appBox');
    box.put('isloggedin', false);
    Constants.isLoggedIn = false;
    SharedPreferences prefs = await sharedPref;
    prefs.setString(PREF_TOKEN, "");
    prefs.setString(PREF_USERID, "");
    prefs.setString(PREF_USERNAME, "");
    prefs.setString(PREF_MOBILENUMBER, "");
    prefs.setString(PREF_EMAILADDRESS, "");
    prefs.setString(PREF_DOB, "");
    prefs.setString(PREF_GENDER, "");
    prefs.setString(PREF_MARRIAGE, "");
    prefs.setString(PREF_DISTRICT, "");
    prefs.setString(PREF_CITY, "");
    prefs.setString(PREF_RASI, "");
    prefs.setString(PREF_NATCHTHIRA, "");
    prefs.setString(PREF_REFERAL_CODE, "");
    prefs.setString(PREF_COUPON_EXIST, "");
    prefs.setString(PREF_USER_RIGHT, "");
    prefs.setString(PREF_CONTENT_REQUEST, "");
    prefs.setString(PREF_ROLE_ID, "");
    prefs.setString(PREF_FCM_TOKEN, "");
    prefs.setString(PREF_IMAGE, "");
    prefs.setString(PREF_ISCREATOR, "");

    Constants.strUserId = "";
    Constants.strUserName = "";
    Constants.strMobileNumber = "";
    Constants.strEmailAddress = "";
    Constants.strDOB = "";
    Constants.strgender = "";
    Constants.strprofileicon = "";
    Constants.strmarriage = "";
    Constants.strdist = "";
    Constants.strcity = "";
    Constants.strrasi = "";
    Constants.strnatchthira = "";
    Constants.strReferralCode = "";
    Constants.strCouponExist = "";
    Constants.strUserRights = "";
    Constants.strContentRequest = "";
    Constants.strRoleId = "";
    Constants.strprofileicon = "";
    Constants.striscreator = "";
  }

  static updateUserInfo(
    String strUserID,
    String strUserName,
    String strMobileNumber,
    String strEmailAddress,
    String strDOB,
    String strReferalCode,
    String strCouponExist,
    String strUserRight,
    String strContentRequest,
    String strRoleId,
    String profileImage,
    String gender,
    String marriage,
    String district,
    String city,
    String rasi,
    String natchathira,
    String isCreator,
  ) async {
    SharedPreferences prefs = await sharedPref;

    prefs.setString(PREF_USERID, strUserID);
    prefs.setString(PREF_USERNAME, strUserName);
    prefs.setString(PREF_MOBILENUMBER, strMobileNumber);
    prefs.setString(PREF_EMAILADDRESS, strEmailAddress);
    prefs.setString(PREF_DOB, strDOB);
    prefs.setString(PREF_GENDER, gender);
    prefs.setString(PREF_MARRIAGE, marriage);
    prefs.setString(PREF_RASI, rasi);
    prefs.setString(PREF_NATCHTHIRA, natchathira);
    prefs.setString(PREF_DISTRICT, district);
    prefs.setString(PREF_CITY, city);
    prefs.setString(PREF_REFERAL_CODE, strReferalCode);
    prefs.setString(PREF_COUPON_EXIST, strCouponExist);
    prefs.setString(PREF_USER_RIGHT, strUserRight);
    prefs.setString(PREF_CONTENT_REQUEST, strContentRequest);
    prefs.setString(PREF_ROLE_ID, strRoleId);
    prefs.setString(PREF_IMAGE, profileImage);
    prefs.setString(PREF_ISCREATOR, isCreator);
  }

  static Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await sharedPref;
    var value = prefs.getString(PREF_TOKEN);
    if (value == null || value == "") {
      return false;
    } else {
      return true;
    }
  }

  static Future<bool> isNotificationEnabled() async {
    SharedPreferences prefs = await sharedPref;
    var value = prefs.getString(PREF_PUSH_NOTIFICATION);
    if (value == null || value == "" || value == "1") {
      return true;
    } else {
      return false;
    }
  }
}
