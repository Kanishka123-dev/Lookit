
class BannerListModel {
    List<Banner>? banners;

    BannerListModel({this.banners});

    BannerListModel.fromJson(Map<String, dynamic> json) {
        banners = json["Banners"] == null ? null : (json["Banners"] as List).map((e) => Banner.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(banners != null) {
            _data["Banners"] = banners?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class Banner {
    int? id;
    String? imgName;
    String? appName;
    int? status;
    dynamic actionUrl;
    String? fullImgPath;

    Banner({this.id, this.imgName, this.appName, this.status, this.actionUrl, this.fullImgPath});

    Banner.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        imgName = json["img_name"];
        appName = json["app_name"];
        status = json["status"];
        actionUrl = json["action_url"];
        fullImgPath = json["FullImgPath"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["img_name"] = imgName;
        _data["app_name"] = appName;
        _data["status"] = status;
        _data["action_url"] = actionUrl;
        _data["FullImgPath"] = fullImgPath;
        return _data;
    }
}