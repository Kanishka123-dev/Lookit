class PoruthamData {
  final String rasistarwomen;
  final String rasistarmen;
  final String yonisignwomen;
  final String yonisignmen;
  final String rasiathipathiwomen;
  final String rasiathipathimen;
  final String kanaastrowomen;
  final String kanaastromen;
  final String rasinamewomen;
  final String rasinameomen;
  final double poruthamScore;
  final List<PoruthamItem> poruthams;

  PoruthamData({
    required this.rasistarwomen,
    required this.rasistarmen,
    required this.yonisignwomen,
    required this.yonisignmen,
    required this.rasiathipathiwomen,
    required this.rasiathipathimen,
    required this.kanaastrowomen,
    required this.kanaastromen,
    required this.rasinamewomen,
    required this.rasinameomen,
    required this.poruthamScore,
    required this.poruthams,
  });

  factory PoruthamData.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return PoruthamData(
        rasistarwomen: '',
        rasistarmen: '',
        yonisignwomen: '',
        yonisignmen: '',
        rasiathipathiwomen: '',
        rasiathipathimen: '',
        kanaastrowomen: '',
        kanaastromen: '',
        rasinamewomen: '',
        rasinameomen: '',
        poruthamScore: 0,
        poruthams: [],
      );
    }

    return PoruthamData(
      rasistarwomen: json['rasistarwomen'] ?? '',
      rasistarmen: json['rasistarmen'] ?? '',
      yonisignwomen: json['yonisignwomen'] ?? '',
      yonisignmen: json['yonisignmen'] ?? '',
      rasiathipathiwomen: json['rasiathipathiwomen'] ?? '',
      rasiathipathimen: json['rasiathipathimen'] ?? '',
      kanaastrowomen: json['kanaastrowomen'] ?? '',
      kanaastromen: json['kanaastromen'] ?? '',
      rasinamewomen: json['rasinamewomen'] ?? '',
      rasinameomen: json['rasinamemen'] ?? '',
      poruthamScore: (json['poruthamScore'] as num?)?.toDouble() ?? 0.0,
      poruthams: (json['poruthams'] as List?)
              ?.map((e) => PoruthamItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PoruthamItem {
  final int id;
  final String name;
  final String poruthameng;
  final String status;

  PoruthamItem({
    required this.id,
    required this.name,
    required this.poruthameng,
    required this.status,
  });

  factory PoruthamItem.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return PoruthamItem(
        id: 0,
        name: '',
        poruthameng: '',
        status: '',
      );
    }

    return PoruthamItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      poruthameng: json['poruthameng'] ?? '',
      status: json['status'] ?? '',
    );
  }

  bool get isPassed => status.toLowerCase() == 'pass';
}
