//new
class OfflineHomeModel {
  Homedates? homedates;
  Panchangam? panchangam;
  PanchangamInfo? panchangamInfo;
  ChandrastamamRasi? chandrastamamRasi;
  Chandrastamam? chandrastamam;
  Sunmoon? sunmoon;
  List<RasiDaily>? rasiDaily;
  CustomData? customData;
  List<GpanchangamDay>? gpanchangamDay;
  List<GpanchangamDay>? gpanchangamNight;
  List<GpanchangamDay>? horaDay;
  List<GpanchangamDay>? horaNight;
  PanchangamDetail? panchangamDetail;

  OfflineHomeModel(
      {this.homedates,
      this.panchangam,
      this.panchangamInfo,
      this.chandrastamamRasi,
      this.chandrastamam,
      this.sunmoon,
      this.rasiDaily,
      this.customData,
      this.gpanchangamDay,
      this.gpanchangamNight,
      this.horaDay,
      this.horaNight,
      this.panchangamDetail});

  OfflineHomeModel.fromJson(Map<String, dynamic> json) {
    homedates = json['homedates'] != null
        ? Homedates.fromJson(json['homedates'])
        : null;
    panchangam = json['panchangam'] != null
        ? Panchangam.fromJson(json['panchangam'])
        : null;
    panchangamInfo = json['panchangamInfo'] != null
        ? PanchangamInfo.fromJson(json['panchangamInfo'])
        : null;
    chandrastamamRasi = json['chandrastamamRasi'] != null
        ? ChandrastamamRasi.fromJson(json['chandrastamamRasi'])
        : null;
    chandrastamam = json['chandrastamam'] != null
        ? Chandrastamam.fromJson(json['chandrastamam'])
        : null;
    sunmoon =
        json['sunmoon'] != null ? Sunmoon.fromJson(json['sunmoon']) : null;
    if (json['rasiDaily'] != null) {
      rasiDaily = <RasiDaily>[];
      json['rasiDaily'].forEach((v) {
        rasiDaily!.add(RasiDaily.fromJson(v));
      });
    }
    customData = json['customData'] != null
        ? CustomData.fromJson(json['customData'])
        : null;
    if (json['gpanchangamDay'] != null) {
      gpanchangamDay = <GpanchangamDay>[];
      json['gpanchangamDay'].forEach((v) {
        gpanchangamDay!.add(GpanchangamDay.fromJson(v));
      });
    }
    if (json['gpanchangamNight'] != null) {
      gpanchangamNight = <GpanchangamDay>[];
      json['gpanchangamNight'].forEach((v) {
        gpanchangamNight!.add(GpanchangamDay.fromJson(v));
      });
    }
    if (json['horaDay'] != null) {
      horaDay = <GpanchangamDay>[];
      json['horaDay'].forEach((v) {
        horaDay!.add(GpanchangamDay.fromJson(v));
      });
    }
    if (json['horaNight'] != null) {
      horaNight = <GpanchangamDay>[];
      json['horaNight'].forEach((v) {
        horaNight!.add(GpanchangamDay.fromJson(v));
      });
    }
    panchangamDetail = json['panchangamDetail'] != null
        ? PanchangamDetail.fromJson(json['panchangamDetail'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (homedates != null) {
      data['homedates'] = homedates!.toJson();
    }
    if (panchangam != null) {
      data['panchangam'] = panchangam!.toJson();
    }
    if (panchangamInfo != null) {
      data['panchangamInfo'] = panchangamInfo!.toJson();
    }
    if (chandrastamamRasi != null) {
      data['chandrastamamRasi'] = chandrastamamRasi!.toJson();
    }
    if (chandrastamam != null) {
      data['chandrastamam'] = chandrastamam!.toJson();
    }
    if (sunmoon != null) {
      data['sunmoon'] = sunmoon!.toJson();
    }
    if (rasiDaily != null) {
      data['rasiDaily'] = rasiDaily!.map((v) => v.toJson()).toList();
    }
    if (customData != null) {
      data['customData'] = customData!.toJson();
    }
    if (gpanchangamDay != null) {
      data['gpanchangamDay'] = gpanchangamDay!.map((v) => v.toJson()).toList();
    }
    if (gpanchangamNight != null) {
      data['gpanchangamNight'] =
          gpanchangamNight!.map((v) => v.toJson()).toList();
    }
    if (horaDay != null) {
      data['horaDay'] = horaDay!.map((v) => v.toJson()).toList();
    }
    if (horaNight != null) {
      data['horaNight'] = horaNight!.map((v) => v.toJson()).toList();
    }
    if (panchangamDetail != null) {
      data['panchangamDetail'] = panchangamDetail!.toJson();
    }
    return data;
  }
}

class Homedates {
  int? tamilDate;
  String? tamilMonth;
  String? tamilYear;
  String? engMonth;
  String? engweekDay;
  String? tamilWeekDay;
  String? humanFormat;

  Homedates(
      {this.tamilDate,
      this.tamilMonth,
      this.tamilYear,
      this.engMonth,
      this.engweekDay,
      this.tamilWeekDay,
      this.humanFormat});

  Homedates.fromJson(Map<String, dynamic> json) {
    tamilDate = json['tamilDate'];
    tamilMonth = json['tamilMonth'];
    tamilYear = json['tamilYear'];
    engMonth = json['engMonth'];
    engweekDay = json['engweekDay'];
    tamilWeekDay = json['tamilWeekDay'];
    humanFormat = json['humanFormat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['tamilDate'] = tamilDate;
    data['tamilMonth'] = tamilMonth;
    data['tamilYear'] = tamilYear;
    data['engMonth'] = engMonth;
    data['engweekDay'] = engweekDay;
    data['tamilWeekDay'] = tamilWeekDay;
    data['humanFormat'] = humanFormat;
    return data;
  }
}

class Panchangam {
  String? info;

  Panchangam({this.info});

  Panchangam.fromJson(Map<String, dynamic> json) {
    info = json['info'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['info'] = info;
    return data;
  }
}

class PanchangamInfo {
  String? nneramMrg;
  String? nneramEve;
  String? gneramMrg;
  Null? gneramEve;
  String? muhurtham;
  String? festivalInfo;
  String? thithiimages;

  PanchangamInfo(
      {this.nneramMrg,
      this.nneramEve,
      this.gneramMrg,
      this.gneramEve,
      this.muhurtham,
      this.festivalInfo,
      this.thithiimages});

  PanchangamInfo.fromJson(Map<String, dynamic> json) {
    nneramMrg = json['nneram_mrg'];
    nneramEve = json['nneram_eve'];
    gneramMrg = json['gneram_mrg'];
    gneramEve = json['gneram_eve'];
    muhurtham = json['muhurtham'];
    festivalInfo = json['festival_info'];
    thithiimages = json['thithiimages'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['nneram_mrg'] = nneramMrg;
    data['nneram_eve'] = nneramEve;
    data['gneram_mrg'] = gneramMrg;
    data['gneram_eve'] = gneramEve;
    data['muhurtham'] = muhurtham;
    data['festival_info'] = festivalInfo;
    data['thithiimages'] = thithiimages;
    return data;
  }
}

class ChandrastamamRasi {
  String? rashiName;
  String? startDate;
  String? endDate;
  String? startTime;
  String? endTime;

  ChandrastamamRasi(
      {this.rashiName,
      this.startDate,
      this.endDate,
      this.startTime,
      this.endTime});

  ChandrastamamRasi.fromJson(Map<String, dynamic> json) {
    rashiName = json['rashi_name'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    startTime = json['start_time'];
    endTime = json['end_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['rashi_name'] = rashiName;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['start_time'] = startTime;
    data['end_time'] = endTime;
    return data;
  }
}

class Chandrastamam {
  String? details;

  Chandrastamam({this.details});

  Chandrastamam.fromJson(Map<String, dynamic> json) {
    details = json['details'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['details'] = details;
    return data;
  }
}

class Sunmoon {
  String? sunRise;
  String? sunSet;
  String? moonRise;
  String? moonSet;

  Sunmoon({this.sunRise, this.sunSet, this.moonRise, this.moonSet});

  Sunmoon.fromJson(Map<String, dynamic> json) {
    sunRise = json['sun_rise'];
    sunSet = json['sun_set'];
    moonRise = json['moon_rise'];
    moonSet = json['moon_set'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['sun_rise'] = sunRise;
    data['sun_set'] = sunSet;
    data['moon_rise'] = moonRise;
    data['moon_set'] = moonSet;
    return data;
  }
}

class RasiDaily {
  String? name;
  String? info;

  RasiDaily({this.name, this.info});

  RasiDaily.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    info = json['info'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['name'] = name;
    data['info'] = info;
    return data;
  }
}

class CustomData {
  String? raguM;
  String? raguE;
  String? yamaM;
  String? yamaE;
  String? kuligaiM;
  String? kuligaiE;

  CustomData(
      {this.raguM,
      this.raguE,
      this.yamaM,
      this.yamaE,
      this.kuligaiM,
      this.kuligaiE});

  CustomData.fromJson(Map<String, dynamic> json) {
    raguM = json['ragu_m'];
    raguE = json['ragu_e'];
    yamaM = json['yama_m'];
    yamaE = json['yama_e'];
    kuligaiM = json['kuligai_m'];
    kuligaiE = json['kuligai_e'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['ragu_m'] = raguM;
    data['ragu_e'] = raguE;
    data['yama_m'] = yamaM;
    data['yama_e'] = yamaE;
    data['kuligai_m'] = kuligaiM;
    data['kuligai_e'] = kuligaiE;
    return data;
  }
}

class GpanchangamDay {
  String? horaName;
  String? horaTime;

  GpanchangamDay({this.horaName, this.horaTime});

  GpanchangamDay.fromJson(Map<String, dynamic> json) {
    horaName = json['hora_name'];
    horaTime = json['hora_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['hora_name'] = horaName;
    data['hora_time'] = horaTime;
    return data;
  }
}

class PanchangamDetail {
  List<Panchangam>? panchangam;
  List<Panchangam>? mangalaNeram;
  List<Panchangam>? dishai;
  List<Panchangam>? moon;

  PanchangamDetail(
      {this.panchangam, this.mangalaNeram, this.dishai, this.moon});

  PanchangamDetail.fromJson(Map<String, dynamic> json) {
    if (json['Panchangam'] != null) {
      panchangam = <Panchangam>[];
      json['Panchangam'].forEach((v) {
        panchangam!.add(Panchangam.fromJson(v));
      });
    }
    if (json['MangalaNeram'] != null) {
      mangalaNeram = <Panchangam>[];
      json['MangalaNeram'].forEach((v) {
        mangalaNeram!.add(Panchangam.fromJson(v));
      });
    }
    if (json['Dishai'] != null) {
      dishai = <Panchangam>[];
      json['Dishai'].forEach((v) {
        dishai!.add(Panchangam.fromJson(v));
      });
    }
    if (json['Moon'] != null) {
      moon = <Panchangam>[];
      json['Moon'].forEach((v) {
        moon!.add(Panchangam.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (panchangam != null) {
      data['Panchangam'] = panchangam!.map((v) => v.toJson()).toList();
    }
    if (mangalaNeram != null) {
      data['MangalaNeram'] = mangalaNeram!.map((v) => v.toJson()).toList();
    }
    if (dishai != null) {
      data['Dishai'] = dishai!.map((v) => v.toJson()).toList();
    }
    if (moon != null) {
      data['Moon'] = moon!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

// class Panchangam {
//   String? name;
//   String? value;

//   Panchangam({this.name, this.value});

//   Panchangam.fromJson(Map<String, dynamic> json) {
//     name = json['name'];
//     value = json['value'];
//   }

//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = Map<String, dynamic>();
//     data['name'] = this.name;
//     data['value'] = this.value;
//     return data;
//   }
// }
