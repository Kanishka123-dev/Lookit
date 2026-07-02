class OfflineThirukuralDetailModel {
  int? number;
  String? line1;
  String? line2;
  String? translation;
  String? mv;
  String? sp;
  String? mk;
  String? explanation;
  String? couplet;
  String? transliteration1;
  String? transliteration2;
  String? chapter;
  String? section;
  String? unit;

  OfflineThirukuralDetailModel(
      {this.number,
      this.line1,
      this.line2,
      this.translation,
      this.mv,
      this.sp,
      this.mk,
      this.explanation,
      this.couplet,
      this.transliteration1,
      this.transliteration2,
      this.chapter,
      this.section,
      this.unit});

  OfflineThirukuralDetailModel.fromJson(Map<String, dynamic> json) {
    number = json['Number'];
    line1 = json['Line1'];
    line2 = json['Line2'];
    translation = json['Translation'];
    mv = json['mv'];
    sp = json['sp'];
    mk = json['mk'];
    explanation = json['explanation'];
    couplet = json['couplet'];
    transliteration1 = json['transliteration1'];
    transliteration2 = json['transliteration2'];
    chapter = json['chapter'];
    section = json['section'];
    unit = json['unit'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Number'] = number;
    data['Line1'] = line1;
    data['Line2'] = line2;
    data['Translation'] = translation;
    data['mv'] = mv;
    data['sp'] = sp;
    data['mk'] = mk;
    data['explanation'] = explanation;
    data['couplet'] = couplet;
    data['transliteration1'] = transliteration1;
    data['transliteration2'] = transliteration2;
    data['chapter'] = chapter;
    data['section'] = section;
    data['unit'] = unit;
    return data;
  }
}
