class OfflineCommonDataModel {
  List<HoroAttributesData>? horoAttributes;
  List<HoroAttributesInfoData>? horoAttributesInfo;
  List<ThirukuralInfoData>? thirukuralInfo;
  List<ThirukuralDetailData>? thirukuralDetail;
  List<DivyasthalamData>? divyasthalam;
  List<SitharInfoData>? sitharInfo;

  OfflineCommonDataModel(
      {this.horoAttributes,
      this.horoAttributesInfo,
      this.thirukuralInfo,
      this.thirukuralDetail,
      this.divyasthalam,
      this.sitharInfo});

  OfflineCommonDataModel.fromJson(Map<String, dynamic> json) {
    if (json['horoAttributes'] != null) {
      horoAttributes = <HoroAttributesData>[];
      json['horoAttributes'].forEach((v) {
        horoAttributes!.add(HoroAttributesData.fromJson(v));
      });
    }
    if (json['horoAttributesInfo'] != null) {
      horoAttributesInfo = <HoroAttributesInfoData>[];
      json['horoAttributesInfo'].forEach((v) {
        horoAttributesInfo!.add(HoroAttributesInfoData.fromJson(v));
      });
    }
    if (json['thirukuralInfo'] != null) {
      thirukuralInfo = <ThirukuralInfoData>[];
      json['thirukuralInfo'].forEach((v) {
        thirukuralInfo!.add(ThirukuralInfoData.fromJson(v));
      });
    }
    if (json['thirukuralDetail'] != null) {
      thirukuralDetail = <ThirukuralDetailData>[];
      json['thirukuralDetail'].forEach((v) {
        thirukuralDetail!.add(ThirukuralDetailData.fromJson(v));
      });
    }
    if (json['divyasthalam'] != null) {
      divyasthalam = <DivyasthalamData>[];
      json['divyasthalam'].forEach((v) {
        divyasthalam!.add(DivyasthalamData.fromJson(v));
      });
    }
    if (json['sitharInfo'] != null) {
      sitharInfo = <SitharInfoData>[];
      json['sitharInfo'].forEach((v) {
        sitharInfo!.add(SitharInfoData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (horoAttributes != null) {
      data['horoAttributes'] = horoAttributes!.map((v) => v.toJson()).toList();
    }
    if (horoAttributesInfo != null) {
      data['horoAttributesInfo'] =
          horoAttributesInfo!.map((v) => v.toJson()).toList();
    }
    if (thirukuralInfo != null) {
      data['thirukuralInfo'] = thirukuralInfo!.map((v) => v.toJson()).toList();
    }
    if (thirukuralDetail != null) {
      data['thirukuralDetail'] =
          thirukuralDetail!.map((v) => v.toJson()).toList();
    }
    if (divyasthalam != null) {
      data['divyasthalam'] = divyasthalam!.map((v) => v.toJson()).toList();
    }
    if (sitharInfo != null) {
      data['sitharInfo'] = sitharInfo!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class HoroAttributesData {
  String? type;

  HoroAttributesData({this.type});

  HoroAttributesData.fromJson(Map<String, dynamic> json) {
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['type'] = type;
    return data;
  }
}

class HoroAttributesInfoData {
  String? name;
  String? type;

  HoroAttributesInfoData({this.name, this.type});

  HoroAttributesInfoData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['type'] = type;
    return data;
  }
}

class ThirukuralInfoData {
  String? sectionName;
  String? chapterGroupDetailName;
  String? chaptersDetailName;

  ThirukuralInfoData(
      {this.sectionName, this.chapterGroupDetailName, this.chaptersDetailName});

  ThirukuralInfoData.fromJson(Map<String, dynamic> json) {
    sectionName = json['section_name'];
    chapterGroupDetailName = json['chapterGroup_detail_name'];
    chaptersDetailName = json['chapters_detail_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['section_name'] = sectionName;
    data['chapterGroup_detail_name'] = chapterGroupDetailName;
    data['chapters_detail_name'] = chaptersDetailName;
    return data;
  }
}

class ThirukuralDetailData {
  int? number;
  String? line1;
  String? line2;
  String? mv;
  String? sp;
  String? mk;
  String? chapter;
  String? section;
  String? unit;

  ThirukuralDetailData(
      {this.number,
      this.line1,
      this.line2,
      this.mv,
      this.sp,
      this.mk,
      this.chapter,
      this.section,
      this.unit});

  ThirukuralDetailData.fromJson(Map<String, dynamic> json) {
    number = json['Number'];
    line1 = json['Line1'];
    line2 = json['Line2'];
    mv = json['mv'];
    sp = json['sp'];
    mk = json['mk'];
    chapter = json['chapter'];
    section = json['section'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Number'] = number;
    data['Line1'] = line1;
    data['Line2'] = line2;
    data['mv'] = mv;
    data['sp'] = sp;
    data['mk'] = mk;
    data['chapter'] = chapter;
    data['section'] = section;
    data['unit'] = unit;
    return data;
  }
}

class DivyasthalamData {
  String? godname;
  String? city;
  String? district;
  int? id;

  DivyasthalamData({this.godname, this.city, this.district, this.id});

  DivyasthalamData.fromJson(Map<String, dynamic> json) {
    godname = json['godname'];
    city = json['city'];
    district = json['district'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['godname'] = godname;
    data['city'] = city;
    data['district'] = district;
    data['id'] = id;
    return data;
  }
}

class SitharInfoData {
  String? name;
  String? description;
  String? img;

  SitharInfoData({this.name, this.description, this.img});

  SitharInfoData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    description = json['description'];
    img = json['img'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['description'] = description;
    data['img'] = img;
    return data;
  }
}
