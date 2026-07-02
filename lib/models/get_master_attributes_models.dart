
class GetMasterAttributesModels {
    Masterdat? masterdat;

    GetMasterAttributesModels({this.masterdat});

    GetMasterAttributesModels.fromJson(Map<String, dynamic> json) {
        masterdat = json["masterdat"] == null ? null : Masterdat.fromJson(json["masterdat"]);
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(masterdat != null) {
            _data["masterdat"] = masterdat?.toJson();
        }
        return _data;
    }
}

class Masterdat {
    List<Otherwishes>? otherwishes;
    List<Festival>? festival;
    List<Relation>? relation;
    List<Daywishes>? daywishes;

    Masterdat({this.otherwishes, this.festival, this.relation, this.daywishes});

    Masterdat.fromJson(Map<String, dynamic> json) {
        otherwishes = json["otherwishes"] == null ? null : (json["otherwishes"] as List).map((e) => Otherwishes.fromJson(e)).toList();
        festival = json["festival"] == null ? null : (json["festival"] as List).map((e) => Festival.fromJson(e)).toList();
        relation = json["relation"] == null ? null : (json["relation"] as List).map((e) => Relation.fromJson(e)).toList();
        daywishes = json["daywishes"] == null ? null : (json["daywishes"] as List).map((e) => Daywishes.fromJson(e)).toList();
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        if(otherwishes != null) {
            _data["otherwishes"] = otherwishes?.map((e) => e.toJson()).toList();
        }
        if(festival != null) {
            _data["festival"] = festival?.map((e) => e.toJson()).toList();
        }
        if(relation != null) {
            _data["relation"] = relation?.map((e) => e.toJson()).toList();
        }
        if(daywishes != null) {
            _data["daywishes"] = daywishes?.map((e) => e.toJson()).toList();
        }
        return _data;
    }
}

class Daywishes {
    int? id;
    String? name;
    String? engName;
    String? icon;
    int? status;
    String? type;
    String? appName;
    String? fullImgPath;

    Daywishes({this.id, this.name, this.engName, this.icon, this.status, this.type, this.appName, this.fullImgPath});

    Daywishes.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        name = json["name"];
        engName = json["eng_name"];
        icon = json["icon"];
        status = json["status"];
        type = json["type"];
        appName = json["app_name"];
        fullImgPath = json["FullImgPath"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["name"] = name;
        _data["eng_name"] = engName;
        _data["icon"] = icon;
        _data["status"] = status;
        _data["type"] = type;
        _data["app_name"] = appName;
        _data["FullImgPath"] = fullImgPath;
        return _data;
    }
}

class Relation {
    int? id;
    String? name;
    String? engName;
    String? icon;
    int? status;
    String? type;
    String? appName;
    String? fullImgPath;

    Relation({this.id, this.name, this.engName, this.icon, this.status, this.type, this.appName, this.fullImgPath});

    Relation.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        name = json["name"];
        engName = json["eng_name"];
        icon = json["icon"];
        status = json["status"];
        type = json["type"];
        appName = json["app_name"];
        fullImgPath = json["FullImgPath"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["name"] = name;
        _data["eng_name"] = engName;
        _data["icon"] = icon;
        _data["status"] = status;
        _data["type"] = type;
        _data["app_name"] = appName;
        _data["FullImgPath"] = fullImgPath;
        return _data;
    }
}

class Festival {
    int? id;
    String? name;
    String? engName;
    String? icon;
    int? status;
    String? type;
    String? appName;
    String? fullImgPath;

    Festival({this.id, this.name, this.engName, this.icon, this.status, this.type, this.appName, this.fullImgPath});

    Festival.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        name = json["name"];
        engName = json["eng_name"];
        icon = json["icon"];
        status = json["status"];
        type = json["type"];
        appName = json["app_name"];
        fullImgPath = json["FullImgPath"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["name"] = name;
        _data["eng_name"] = engName;
        _data["icon"] = icon;
        _data["status"] = status;
        _data["type"] = type;
        _data["app_name"] = appName;
        _data["FullImgPath"] = fullImgPath;
        return _data;
    }
}

class Otherwishes {
    int? id;
    String? name;
    String? engName;
    String? icon;
    int? status;
    String? type;
    String? appName;
    String? fullImgPath;

    Otherwishes({this.id, this.name, this.engName, this.icon, this.status, this.type, this.appName, this.fullImgPath});

    Otherwishes.fromJson(Map<String, dynamic> json) {
        id = json["id"];
        name = json["name"];
        engName = json["eng_name"];
        icon = json["icon"];
        status = json["status"];
        type = json["type"];
        appName = json["app_name"];
        fullImgPath = json["FullImgPath"];
    }

    Map<String, dynamic> toJson() {
        final Map<String, dynamic> _data = <String, dynamic>{};
        _data["id"] = id;
        _data["name"] = name;
        _data["eng_name"] = engName;
        _data["icon"] = icon;
        _data["status"] = status;
        _data["type"] = type;
        _data["app_name"] = appName;
        _data["FullImgPath"] = fullImgPath;
        return _data;
    }
}