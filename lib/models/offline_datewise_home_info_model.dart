import 'dart:convert';

class OfflineDateWiseHomeInfoModel {
  DailyInfo? dailyInfo;
  HomedateDate? homedates;
  PanchangamData? panchangam;
  PanchangamInfoData? panchangamInfo;
  ChandrastamamRasiData? chandrastamamRasi;
  List<ChandrastamamData>? chandrastamam;
  SunmoonData? sunmoon;
  List<RasiDailyData>? rasiDaily;
  CustomDataData? customData;
  List<HoraInfoData>? gpanchangamDay;
  List<HoraInfoData>? gpanchangamNight;
  List<HoraInfoData>? horaDay;
  List<HoraInfoData>? horaNight;
  PanchangamDetail? panchangamDetail;

  OfflineDateWiseHomeInfoModel(
      {this.dailyInfo,
      this.homedates,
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

  OfflineDateWiseHomeInfoModel.fromJson(Map<String, dynamic> json) {
    dailyInfo = json['dailyInfo'] != null
        ? DailyInfo.fromJson(json['dailyInfo'])
        : null;
    homedates = json['homedates'] != null
        ? HomedateDate.fromJson(json['homedates'])
        : null;
    panchangam = json['panchangam'] != null
        ? PanchangamData.fromJson(json['panchangam'])
        : null;
    panchangamInfo = json['panchangamInfo'] != null
        ? PanchangamInfoData.fromJson(json['panchangamInfo'])
        : null;
    chandrastamamRasi = json['chandrastamamRasi'] != null
        ? ChandrastamamRasiData.fromJson(json['chandrastamamRasi'])
        : null;

    if (json['chandrastamam'] != null) {
      chandrastamam = <ChandrastamamData>[];

      json['chandrastamam'].forEach((v) {
        chandrastamam!.add(ChandrastamamData.fromJson(v));
      });
    }
    sunmoon =
        json['sunmoon'] != null ? SunmoonData.fromJson(json['sunmoon']) : null;
    if (json['rasiDaily'] != null) {
      rasiDaily = <RasiDailyData>[];
      json['rasiDaily'].forEach((v) {
        rasiDaily!.add(RasiDailyData.fromJson(v));
      });
    }
    customData = json['customData'] != null
        ? CustomDataData.fromJson(json['customData'])
        : null;
    if (json['gpanchangamDay'] != null) {
      gpanchangamDay = <HoraInfoData>[];
      json['gpanchangamDay'].forEach((v) {
        gpanchangamDay!.add(HoraInfoData.fromJson(v));
      });
    }
    if (json['gpanchangamNight'] != null) {
      gpanchangamNight = <HoraInfoData>[];
      json['gpanchangamNight'].forEach((v) {
        gpanchangamNight!.add(HoraInfoData.fromJson(v));
      });
    }
    if (json['horaDay'] != null) {
      horaDay = <HoraInfoData>[];
      json['horaDay'].forEach((v) {
        horaDay!.add(HoraInfoData.fromJson(v));
      });
    }
    if (json['horaNight'] != null) {
      horaNight = <HoraInfoData>[];
      json['horaNight'].forEach((v) {
        horaNight!.add(HoraInfoData.fromJson(v));
      });
    }
    panchangamDetail = json['panchangamDetail'] != null
        ? PanchangamDetail.fromJson(json['panchangamDetail'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (dailyInfo != null) {
      data['dailyInfo'] = dailyInfo!.toJson();
    }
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
      data['chandrastamam'] = chandrastamam!.map((v) => v.toJson()).toList();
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

class DailyInfo {
  String karanan;
  String sunrise;
  String starDetails;
  String karanamDetails;
  String sulam;
  String parikaram;
  String namyogam;
  String amirthathiyogam;
  String nethiram;
  String jeevan;
  String mainDays;
  String subDays;
  String dayDetails;
  String pirai;
  String? chandrastamam;

  DailyInfo({
    required this.karanan,
    required this.sunrise,
    required this.starDetails,
    required this.karanamDetails,
    required this.sulam,
    required this.parikaram,
    required this.namyogam,
    required this.amirthathiyogam,
    required this.nethiram,
    required this.jeevan,
    required this.mainDays,
    required this.subDays,
    required this.dayDetails,
    required this.pirai,
    this.chandrastamam,
  });

  factory DailyInfo.fromJson(Map<String, dynamic> json) => DailyInfo(
        karanan: json["Karanan"],
        sunrise: json["Sunrise"],
        starDetails: json["StarDetails"],
        karanamDetails: json["KaranamDetails"],
        sulam: json["Sulam"],
        parikaram: json["Parikaram"],
        namyogam: json["Namyogam"],
        amirthathiyogam: json["Amirthathiyogam"],
        nethiram: json["Nethiram"],
        jeevan: json["Jeevan"],
        mainDays: json["MainDays"],
        subDays: json["SubDays"],
        dayDetails: json["DayDetails"],
        pirai: json["Pirai"],
        chandrastamam: json["Chandrastamam"] ?? "",
      );

  Map<String, dynamic> toJson() => {
        "Karanan": karanan,
        "Sunrise": sunrise,
        "StarDetails": starDetails,
        "KaranamDetails": karanamDetails,
        "Sulam": sulam,
        "Parikaram": parikaram,
        "Namyogam": namyogam,
        "Amirthathiyogam": amirthathiyogam,
        "Nethiram": nethiram,
        "Jeevan": jeevan,
        "MainDays": mainDays,
        "SubDays": subDays,
        "DayDetails": dayDetails,
        "Pirai": pirai,
        "Chandrastamam": chandrastamam,
      };
}

class HomedateDate {
  int? tamilDate;
  String? tamilMonth;
  String? tamilYear;
  String? engMonth;
  String? engweekDay;
  String? tamilWeekDay;
  String? humanFormat;

  HomedateDate(
      {this.tamilDate,
      this.tamilMonth,
      this.tamilYear,
      this.engMonth,
      this.engweekDay,
      this.tamilWeekDay,
      this.humanFormat});

  HomedateDate.fromJson(Map<String, dynamic> json) {
    tamilDate = json['tamilDate'];
    tamilMonth = json['tamilMonth'];
    tamilYear = json['tamilYear'];
    engMonth = json['engMonth'];
    engweekDay = json['engweekDay'];
    tamilWeekDay = json['tamilWeekDay'];
    humanFormat = json['humanFormat'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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

class PanchangamData {
  PanchangamInfo? info;

  PanchangamData({
    this.info,
  });

  PanchangamData.fromJson(Map<String, dynamic> json) {
    info = PanchangamInfo.fromJson(jsonDecode(json['info']));
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['info'] = jsonEncode(info?.toJson());
    return data;
  }
}

class PanchangamInfo {
  String? nakshatra;
  String? nakshatraTime;
  String? tithi;
  String? tithiTime;
  String? yogam;
  String? chandrastram;

  PanchangamInfo({
    this.nakshatra,
    this.nakshatraTime,
    this.tithi,
    this.tithiTime,
    this.yogam,
    this.chandrastram,
  });

  PanchangamInfo.fromJson(Map<String, dynamic> json) {
    nakshatra = json['nakshatra'];
    nakshatraTime = json['nakshatraTime'];
    tithi = json['tithi'];
    tithiTime = json['tithiTime'];
    yogam = json['yogam'];
    chandrastram = json['chandrastram'];
  }

  // Convert info back to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['nakshatra'] = nakshatra;
    data['nakshatraTime'] = nakshatraTime;
    data['tithi'] = tithi;
    data['tithiTime'] = tithiTime;
    data['yogam'] = yogam;
    data['chandrastram'] = chandrastram;
    return data;
  }
}

class PanchangamInfoData {
  String? nneramMrg;
  String? nneramEve;
  String? gneramMrg;
  dynamic gneramEve;
  String? muhurtham;
  String? festivalInfo;
  String? thithiimages;
  String? tmonth;
  String? tyear;
  int? tdate;
  String? dayAuspicious;

  PanchangamInfoData(
      {this.nneramMrg,
      this.nneramEve,
      this.gneramMrg,
      this.gneramEve,
      this.muhurtham,
      this.festivalInfo,
      this.tmonth,
      this.tyear,
      this.tdate,
      this.dayAuspicious,
      this.thithiimages});

  PanchangamInfoData.fromJson(Map<String, dynamic> json) {
    nneramMrg = json['nneram_mrg'];
    nneramEve = json['nneram_eve'];
    gneramMrg = json['gneram_mrg'];
    gneramEve = json['gneram_eve'];
    muhurtham = json['muhurtham'];
    festivalInfo = json['festival_info'];
    thithiimages = json['thithiimages'];
    tmonth = json['tmonth'];
    tyear = json['tyear'];
    tdate = json['tdate'];
    dayAuspicious = json['dayAuspicious'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['nneram_mrg'] = nneramMrg;
    data['nneram_eve'] = nneramEve;
    data['gneram_mrg'] = gneramMrg;
    data['gneram_eve'] = gneramEve;
    data['muhurtham'] = muhurtham;
    data['festival_info'] = festivalInfo;
    data['thithiimages'] = thithiimages;
    data['tmonth'] = tmonth;
    data['tyear'] = tyear;
    data['tdate'] = tdate;
    data['dayAuspicious'] = dayAuspicious;
    return data;
  }
}

class ChandrastamamRasiData {
  String? rashiName;
  String? startDate;
  String? endDate;
  String? startTime;
  String? endTime;

  ChandrastamamRasiData(
      {this.rashiName,
      this.startDate,
      this.endDate,
      this.startTime,
      this.endTime});

  ChandrastamamRasiData.fromJson(Map<String, dynamic> json) {
    rashiName = json['rashi_name'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    startTime = json['start_time'];
    endTime = json['end_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['rashi_name'] = rashiName;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['start_time'] = startTime;
    data['end_time'] = endTime;
    return data;
  }
}

class ChandrastamamData {
  String? details;

  ChandrastamamData({this.details});

  ChandrastamamData.fromJson(Map<String, dynamic> json) {
    details = json['details'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['details'] = details;
    return data;
  }
}

class SunmoonData {
  String? sunRise;
  String? sunSet;
  String? moonRise;
  String? moonSet;

  SunmoonData({this.sunRise, this.sunSet, this.moonRise, this.moonSet});

  SunmoonData.fromJson(Map<String, dynamic> json) {
    sunRise = json['sun_rise'];
    sunSet = json['sun_set'];
    moonRise = json['moon_rise'];
    moonSet = json['moon_set'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['sun_rise'] = sunRise;
    data['sun_set'] = sunSet;
    data['moon_rise'] = moonRise;
    data['moon_set'] = moonSet;
    return data;
  }
}

class RasiDailyData {
  String? name;
  String? info;

  RasiDailyData({this.name, this.info});

  RasiDailyData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    info = json['info'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['info'] = info;
    return data;
  }
}

class CustomDataData {
  String? raguM;
  String? raguE;
  String? yamaM;
  String? yamaE;
  String? kuligaiM;
  String? kuligaiE;

  CustomDataData(
      {this.raguM,
      this.raguE,
      this.yamaM,
      this.yamaE,
      this.kuligaiM,
      this.kuligaiE});

  CustomDataData.fromJson(Map<String, dynamic> json) {
    raguM = json['ragu_m'];
    raguE = json['ragu_e'];
    yamaM = json['yama_m'];
    yamaE = json['yama_e'];
    kuligaiM = json['kuligai_m'];
    kuligaiE = json['kuligai_e'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ragu_m'] = raguM;
    data['ragu_e'] = raguE;
    data['yama_m'] = yamaM;
    data['yama_e'] = yamaE;
    data['kuligai_m'] = kuligaiM;
    data['kuligai_e'] = kuligaiE;
    return data;
  }
}

class InaspiciousDay {
  String? ragu;
  String? yama;
  String? kuligai;

  InaspiciousDay({this.ragu, this.yama, this.kuligai});

  InaspiciousDay.fromJson(Map<String, dynamic> json) {
    ragu = json['ragu'];
    yama = json['yama'];
    kuligai = json['kuligai'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ragu'] = ragu;
    data['yama'] = yama;
    data['kuligai'] = kuligai;
    return data;
  }
}

class HoraInfoData {
  String? horaName;
  String? horaTime;

  HoraInfoData({this.horaName, this.horaTime});

  HoraInfoData.fromJson(Map<String, dynamic> json) {
    horaName = json['hora_name'];
    horaTime = json['hora_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['hora_name'] = horaName;
    data['hora_time'] = horaTime;
    return data;
  }
}

class PanchangamDetail {
  List<PanchangamData>? panchangam;
  List<PanchangamData>? mangalaNeram;
  List<PanchangamData>? dishai;
  List<PanchangamData>? moon;

  PanchangamDetail(
      {this.panchangam, this.mangalaNeram, this.dishai, this.moon});

  PanchangamDetail.fromJson(Map<String, dynamic> json) {
    if (json['Panchangam'] != null) {
      panchangam = <PanchangamData>[];
      json['Panchangam'].forEach((v) {
        panchangam!.add(PanchangamData.fromJson(v));
      });
    }
    if (json['MangalaNeram'] != null) {
      mangalaNeram = <PanchangamData>[];
      json['MangalaNeram'].forEach((v) {
        mangalaNeram!.add(PanchangamData.fromJson(v));
      });
    }
    if (json['Dishai'] != null) {
      dishai = <PanchangamData>[];
      json['Dishai'].forEach((v) {
        dishai!.add(PanchangamData.fromJson(v));
      });
    }
    if (json['Moon'] != null) {
      moon = <PanchangamData>[];
      json['Moon'].forEach((v) {
        moon!.add(PanchangamData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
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

class PanchangamDetailInfo {
  String? name;
  String? value;

  PanchangamDetailInfo({this.name, this.value});

  PanchangamDetailInfo.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['value'] = value;
    return data;
  }
}
