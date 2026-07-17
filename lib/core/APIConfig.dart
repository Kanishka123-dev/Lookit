class APIConfig {
  APIConfig._();

  static String authToken = "";
  static const String baseURL = "https://tnreaders.in/mobile/";
  static const String baseURL2 = "https://tnreaders.in/api/";
  // static const String appURL = "https://${APIConfig.appURL}/api/";
  // static const String appURL = "https://stage.mpdatahub.com/api/";
  static const String appURL = "https://users.mpdatahub.com/api/";
  static const String subURL = "https://tnreaders.in/api/";
  static const String mediaURL = "https://media.mpdatahub.com/";
  static const String appTerms = "https://mpeoples.in/termsandconditions/";
  static const String baseImageURL = "https://${APIConfig.appURL}/";
  static const String shareDeepLinkURL = "https://www.readersmenu.com/";
  static const String apiEditAsset = '${baseURL}edit-asset/';
  static const String apiUpdateGallery = '${baseURL}upload-edit-assets-type';
}
