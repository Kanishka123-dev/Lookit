class Offline2025Json {
  List<Ammavasai>? ammavasai;
  List<Ammavasai>? pournami;
  List<Ammavasai>? chaturthi;
  List<Ammavasai>? shasti;
  List<Ammavasai>? pradosam;
  List<Ammavasai>? sivarathri;
  List<Ammavasai>? ekadashi;
  List<Ammavasai>? astami;
  List<Ammavasai>? navami;
  List<Ammavasai>? dhasami;
  List<Ammavasai>? kiruthigai;

  Offline2025Json(
      {this.ammavasai,
      this.pournami,
      this.chaturthi,
      this.shasti,
      this.pradosam,
      this.sivarathri,
      this.ekadashi,
      this.astami,
      this.navami,
      this.dhasami,
      this.kiruthigai});

  Offline2025Json.fromJson(Map<String, dynamic> json) {
    if (json['Ammavasai'] != null) {
      ammavasai = <Ammavasai>[];
      json['Ammavasai'].forEach((v) {
        ammavasai!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['pournami'] != null) {
      pournami = <Ammavasai>[];
      json['pournami'].forEach((v) {
        pournami!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['chaturthi'] != null) {
      chaturthi = <Ammavasai>[];
      json['chaturthi'].forEach((v) {
        chaturthi!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['shasti'] != null) {
      shasti = <Ammavasai>[];
      json['shasti'].forEach((v) {
        shasti!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['Pradosam'] != null) {
      pradosam = <Ammavasai>[];
      json['Pradosam'].forEach((v) {
        pradosam!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['sivarathri'] != null) {
      sivarathri = <Ammavasai>[];
      json['sivarathri'].forEach((v) {
        sivarathri!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['Ekadashi'] != null) {
      ekadashi = <Ammavasai>[];
      json['Ekadashi'].forEach((v) {
        ekadashi!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['Astami'] != null) {
      astami = <Ammavasai>[];
      json['Astami'].forEach((v) {
        astami!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['Navami'] != null) {
      navami = <Ammavasai>[];
      json['Navami'].forEach((v) {
        navami!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['Dhasami'] != null) {
      dhasami = <Ammavasai>[];
      json['Dhasami'].forEach((v) {
        dhasami!.add(Ammavasai.fromJson(v));
      });
    }
    if (json['kiruthigai'] != null) {
      kiruthigai = <Ammavasai>[];
      json['kiruthigai'].forEach((v) {
        kiruthigai!.add(Ammavasai.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (ammavasai != null) {
      data['Ammavasai'] = ammavasai!.map((v) => v.toJson()).toList();
    }
    if (pournami != null) {
      data['pournami'] = pournami!.map((v) => v.toJson()).toList();
    }
    if (chaturthi != null) {
      data['chaturthi'] = chaturthi!.map((v) => v.toJson()).toList();
    }
    if (shasti != null) {
      data['shasti'] = shasti!.map((v) => v.toJson()).toList();
    }
    if (pradosam != null) {
      data['Pradosam'] = pradosam!.map((v) => v.toJson()).toList();
    }
    if (sivarathri != null) {
      data['sivarathri'] = sivarathri!.map((v) => v.toJson()).toList();
    }
    if (ekadashi != null) {
      data['Ekadashi'] = ekadashi!.map((v) => v.toJson()).toList();
    }
    if (astami != null) {
      data['Astami'] = astami!.map((v) => v.toJson()).toList();
    }
    if (navami != null) {
      data['Navami'] = navami!.map((v) => v.toJson()).toList();
    }
    if (dhasami != null) {
      data['Dhasami'] = dhasami!.map((v) => v.toJson()).toList();
    }
    if (kiruthigai != null) {
      data['kiruthigai'] = kiruthigai!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Ammavasai {
  String? monthInfo;
  String? timingInfo;

  Ammavasai({this.monthInfo, this.timingInfo});

  Ammavasai.fromJson(Map<String, dynamic> json) {
    monthInfo = json['MonthInfo'];
    timingInfo = json['TimingInfo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['MonthInfo'] = monthInfo;
    data['TimingInfo'] = timingInfo;
    return data;
  }
}
