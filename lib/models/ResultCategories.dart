import '../../core/utils/Support.dart';

class ResContentCategory {
  String? id;
  String? parentId;
  String? name;
  String? status;
  String? type;
  String? type2;
  String? position;
  String? isHomepage;
  String? sortorder;
  String? image;
  String? dataQuery;
  String? seoTitle;
  String? seoKeyword;
  String? seoDescription;
  String? fullImgPath;
  String? createdAt;
  String? updatedAt;

  ResContentCategory({
    this.id,
    this.parentId,
    this.name,
    this.status,
    this.type,
    this.type2,
    this.position,
    this.isHomepage,
    this.sortorder,
    this.image,
    this.dataQuery,
    this.seoTitle,
    this.seoKeyword,
    this.seoDescription,
    this.fullImgPath,
    this.createdAt,
    this.updatedAt,
  });

  factory ResContentCategory.fromJson(Map<String, dynamic> json) =>
      ResContentCategory(
        id: formatResponseData(json["id"].toString()),
        parentId: formatResponseData(json["parent_id"].toString()),
        name: formatResponseData(json["name"].toString()),
        status: formatResponseData(json["status"].toString()),
        type: formatResponseData(json["type"].toString()),
        type2: formatResponseData(json["type2"].toString()),
        position: formatResponseData(json["position"].toString()),
        isHomepage: formatResponseData(json["isHomepage"].toString()),
        sortorder: formatResponseData(json["sortorder"].toString()),
        image: formatResponseData(json["image"].toString()),
        dataQuery: formatResponseData(json["data_query"].toString()),
        seoTitle: formatResponseData(json["seo_title"].toString()),
        seoKeyword: formatResponseData(json["seo_keyword"].toString()),
        seoDescription: formatResponseData(json["seo_description"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        updatedAt: formatResponseData(json["updated_at"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "parent_id": parentId,
        "name": name,
        "status": status,
        "type": type,
        "type2": type2,
        "position": position,
        "isHomepage": isHomepage,
        "sortorder": sortorder,
        "image": image,
        "data_query": dataQuery,
        "seo_title": seoTitle,
        "seo_keyword": seoKeyword,
        "seo_description": seoDescription,
        "FullImgPath": fullImgPath,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}

class ResContentSubCategory {
  String? id;
  String? parentId;
  String? name;
  String? status;
  String? type;
  String? type2;
  String? position;
  String? isHomepage;
  String? sortorder;
  String? image;
  String? dataQuery;
  String? seoTitle;
  String? seoKeyword;
  String? seoDescription;
  String? fullImgPath;
  String? createdAt;
  String? updatedAt;

  ResContentSubCategory({
    this.id,
    this.parentId,
    this.name,
    this.status,
    this.type,
    this.type2,
    this.position,
    this.isHomepage,
    this.sortorder,
    this.image,
    this.dataQuery,
    this.seoTitle,
    this.seoKeyword,
    this.seoDescription,
    this.fullImgPath,
    this.createdAt,
    this.updatedAt,
  });

  factory ResContentSubCategory.fromJson(Map<String, dynamic> json) =>
      ResContentSubCategory(
        id: formatResponseData(json["id"].toString()),
        parentId: formatResponseData(json["parent_id"].toString()),
        name: formatResponseData(json["name"].toString()),
        status: formatResponseData(json["status"].toString()),
        type: formatResponseData(json["type"].toString()),
        type2: formatResponseData(json["type2"].toString()),
        position: formatResponseData(json["position"].toString()),
        isHomepage: formatResponseData(json["isHomepage"].toString()),
        sortorder: formatResponseData(json["sortorder"].toString()),
        image: formatResponseData(json["image"].toString()),
        dataQuery: formatResponseData(json["data_query"].toString()),
        seoTitle: formatResponseData(json["seo_title"].toString()),
        seoKeyword: formatResponseData(json["seo_keyword"].toString()),
        seoDescription: formatResponseData(json["seo_description"].toString()),
        fullImgPath: formatResponseData(json["FullImgPath"].toString()),
        createdAt: formatResponseData(json["created_at"].toString()),
        updatedAt: formatResponseData(json["updated_at"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "parent_id": parentId,
        "name": name,
        "status": status,
        "type": type,
        "type2": type2,
        "position": position,
        "isHomepage": isHomepage,
        "sortorder": sortorder,
        "image": image,
        "data_query": dataQuery,
        "seo_title": seoTitle,
        "seo_keyword": seoKeyword,
        "seo_description": seoDescription,
        "FullImgPath": fullImgPath,
        "created_at": createdAt,
        "updated_at": updatedAt,
      };
}
