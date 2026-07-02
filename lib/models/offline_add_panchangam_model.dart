class AddPanchangamModel {
  Data? data;

  AddPanchangamModel({this.data});

  AddPanchangamModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<AddPanchangam>? almanacfortoday;
  List<AddPanchangam>? sunAndMoonCalculations;
  List<AddPanchangam>? hinduLunarDat;
  List<AddPanchangam>? auspiciousTime;
  List<AddPanchangam>? dishaZula;
  List<AddPanchangam>? chandrabalamAndTarabalam;

  Data(
      {this.almanacfortoday,
      this.sunAndMoonCalculations,
      this.hinduLunarDat,
      this.auspiciousTime,
      this.dishaZula,
      this.chandrabalamAndTarabalam});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['Almanacfortoday'] != null) {
      almanacfortoday = <AddPanchangam>[];
      json['Almanacfortoday'].forEach((v) {
        almanacfortoday!.add(new AddPanchangam.fromJson(v));
      });
    }
    if (json['SunAndMoonCalculations'] != null) {
      sunAndMoonCalculations = <AddPanchangam>[];
      json['SunAndMoonCalculations'].forEach((v) {
        sunAndMoonCalculations!.add(new AddPanchangam.fromJson(v));
      });
    }
    if (json['HinduLunarDat'] != null) {
      hinduLunarDat = <AddPanchangam>[];
      json['HinduLunarDat'].forEach((v) {
        hinduLunarDat!.add(new AddPanchangam.fromJson(v));
      });
    }
    if (json['AuspiciousTime'] != null) {
      auspiciousTime = <AddPanchangam>[];
      json['AuspiciousTime'].forEach((v) {
        auspiciousTime!.add(new AddPanchangam.fromJson(v));
      });
    }
    if (json['DishaZula'] != null) {
      dishaZula = <AddPanchangam>[];
      json['DishaZula'].forEach((v) {
        dishaZula!.add(new AddPanchangam.fromJson(v));
      });
    }
    if (json['ChandrabalamAndTarabalam'] != null) {
      chandrabalamAndTarabalam = <AddPanchangam>[];
      json['ChandrabalamAndTarabalam'].forEach((v) {
        chandrabalamAndTarabalam!.add(AddPanchangam.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (almanacfortoday != null) {
      data['Almanacfortoday'] =
          almanacfortoday!.map((v) => v.toJson()).toList();
    }
    if (sunAndMoonCalculations != null) {
      data['SunAndMoonCalculations'] =
          sunAndMoonCalculations!.map((v) => v.toJson()).toList();
    }
    if (hinduLunarDat != null) {
      data['HinduLunarDat'] = hinduLunarDat!.map((v) => v.toJson()).toList();
    }
    if (auspiciousTime != null) {
      data['AuspiciousTime'] = auspiciousTime!.map((v) => v.toJson()).toList();
    }
    if (dishaZula != null) {
      data['DishaZula'] = dishaZula!.map((v) => v.toJson()).toList();
    }
    if (chandrabalamAndTarabalam != null) {
      data['ChandrabalamAndTarabalam'] =
          chandrabalamAndTarabalam!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AddPanchangam {
  int? id;
  String? name;
  String? value;
  String? pdate;
  int? year;
  String? categoryName;

  AddPanchangam(
      {this.id,
      this.name,
      this.value,
      this.pdate,
      this.year,
      this.categoryName});

  AddPanchangam.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    value = json['value'];
    pdate = json['pdate'];
    year = json['year'];
    categoryName = json['CategoryName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = id;
    data['name'] = name;
    data['value'] = value;
    data['pdate'] = pdate;
    data['year'] = year;
    data['CategoryName'] = categoryName;
    return data;
  }
}
