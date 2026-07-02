class OfflineExtraDetailModel {
  List<String>? thirupathi;
  List<String>? fivedivine;
  List<String>? fiveSpirtualLocations;
  List<String>? sivalyam;
  List<String>? sakthipeedangal;
  List<String>? ninekailayam;
  List<String>? thirupugallocations;
  List<String>? alwargal;
  List<String>? nayanmargal;
  List<String>? adhisankarar;
  List<String>? kanjimadam;
  List<String>? sabthakanniyar;
  List<String>? magangal;
  List<String>? rishigal;
  List<String>? homangal;
  List<String>? eightbook;
  List<String>? fivesmallbook;
  List<String>? fivebigbook;
  List<String>? tensong;
  List<String>? sivashapes;
  List<String>? tiruvilaiyadal;
  List<String>? uthrakamigaagamam;

  OfflineExtraDetailModel(
      {this.thirupathi,
      this.fivedivine,
      this.fiveSpirtualLocations,
      this.sivalyam,
      this.sakthipeedangal,
      this.ninekailayam,
      this.thirupugallocations,
      this.alwargal,
      this.nayanmargal,
      this.adhisankarar,
      this.kanjimadam,
      this.sabthakanniyar,
      this.magangal,
      this.rishigal,
      this.homangal,
      this.eightbook,
      this.fivesmallbook,
      this.fivebigbook,
      this.tensong,
      this.sivashapes,
      this.tiruvilaiyadal,
      this.uthrakamigaagamam});

  OfflineExtraDetailModel.fromJson(Map<String, dynamic> json) {
    thirupathi = json['Thirupathi'].cast<String>();
    fivedivine = json['fivedivine'].cast<String>();
    fiveSpirtualLocations = json['FiveSpirtualLocations'].cast<String>();
    sivalyam = json['sivalyam'].cast<String>();
    sakthipeedangal = json['sakthipeedangal'].cast<String>();
    ninekailayam = json['ninekailayam'].cast<String>();
    thirupugallocations = json['thirupugallocations'].cast<String>();
    alwargal = json['Alwargal'].cast<String>();
    nayanmargal = json['Nayanmargal'].cast<String>();
    adhisankarar = json['Adhisankarar'].cast<String>();
    kanjimadam = json['Kanjimadam'].cast<String>();
    sabthakanniyar = json['sabthakanniyar'].cast<String>();
    magangal = json['magangal'].cast<String>();
    rishigal = json['rishigal'].cast<String>();
    homangal = json['Homangal'].cast<String>();
    eightbook = json['eightbook'].cast<String>();
    fivesmallbook = json['fivesmallbook'].cast<String>();
    fivebigbook = json['fivebigbook'].cast<String>();
    tensong = json['tensong'].cast<String>();
    sivashapes = json['sivashapes'].cast<String>();
    tiruvilaiyadal = json['tiruvilaiyadal'].cast<String>();
    uthrakamigaagamam = json['uthrakamigaagamam'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['Thirupathi'] = thirupathi;
    data['fivedivine'] = fivedivine;
    data['FiveSpirtualLocations'] = fiveSpirtualLocations;
    data['sivalyam'] = sivalyam;
    data['sakthipeedangal'] = sakthipeedangal;
    data['ninekailayam'] = ninekailayam;
    data['thirupugallocations'] = thirupugallocations;
    data['Alwargal'] = alwargal;
    data['Nayanmargal'] = nayanmargal;
    data['Adhisankarar'] = adhisankarar;
    data['Kanjimadam'] = kanjimadam;
    data['sabthakanniyar'] = sabthakanniyar;
    data['magangal'] = magangal;
    data['rishigal'] = rishigal;
    data['Homangal'] = homangal;
    data['eightbook'] = eightbook;
    data['fivesmallbook'] = fivesmallbook;
    data['fivebigbook'] = fivebigbook;
    data['tensong'] = tensong;
    data['sivashapes'] = sivashapes;
    data['tiruvilaiyadal'] = tiruvilaiyadal;
    data['uthrakamigaagamam'] = uthrakamigaagamam;
    return data;
  }
}
