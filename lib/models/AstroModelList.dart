class AstroModelList {
    String panchangamdefinition;
    String panchangamAttributes;
    List<Starandgod> starandgod;
    List<Planetandstar> planetandstar;
    Kattam kattam;
    Kattam moonday;
    List<Rasis> rasi;

    AstroModelList({
        required this.panchangamdefinition,
        required this.panchangamAttributes,
        required this.starandgod,
        required this.planetandstar,
        required this.kattam,
        required this.moonday,
        required this.rasi,
    });

    factory AstroModelList.fromJson(Map<String, dynamic> json) => AstroModelList(
        panchangamdefinition: json["panchangamdefinition"],
        panchangamAttributes: json["panchangam-attributes"],
        starandgod: List<Starandgod>.from(json["starandgod"].map((x) => Starandgod.fromJson(x))),
        planetandstar: List<Planetandstar>.from(json["planetandstar"].map((x) => Planetandstar.fromJson(x))),
        kattam: Kattam.fromJson(json["kattam"]),
        moonday: Kattam.fromJson(json["moonday"]),
        rasi: List<Rasis>.from(json["rasi"].map((x) => Rasis.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "panchangamdefinition": panchangamdefinition,
        "panchangam-attributes": panchangamAttributes,
        "starandgod": List<dynamic>.from(starandgod.map((x) => x.toJson())),
        "planetandstar": List<dynamic>.from(planetandstar.map((x) => x.toJson())),
        "kattam": kattam.toJson(),
        "moonday": moonday.toJson(),
        "rasi": List<dynamic>.from(rasi.map((x) => x.toJson())),
    };
}

class Kattam {
    String description;
    List<Info> info;

    Kattam({
        required this.description,
        required this.info,
    });

    factory Kattam.fromJson(Map<String, dynamic> json) => Kattam(
        description: json["description"],
        info: List<Info>.from(json["info"].map((x) => Info.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "description": description,
        "info": List<dynamic>.from(info.map((x) => x.toJson())),
    };
}

class Info {
    String name;
    String desc;

    Info({
        required this.name,
        required this.desc,
    });

    factory Info.fromJson(Map<String, dynamic> json) => Info(
        name: json["name"],
        desc: json["desc"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "desc": desc,
    };
}

class Planetandstar {
    String planet;
    String star;
    String image;
    String directions;
    String wifename;
    String color;
    String templename;

    Planetandstar({
        required this.planet,
        required this.star,
        required this.image,
        required this.directions,
        required this.wifename,
        required this.color,
        required this.templename,
    });

    factory Planetandstar.fromJson(Map<String, dynamic> json) => Planetandstar(
        planet: json["planet"],
        star: json["star"],
        image: json["image"],
        directions: json["directions"],
        wifename: json["wifename"],
        color: json["color"],
        templename: json["Templename"],
    );

    Map<String, dynamic> toJson() => {
        "planet": planet,
        "star": star,
        "image": image,
        "directions": directions,
        "wifename": wifename,
        "color": color,
        "Templename": templename,
    };
}

class Rasis {
    int id;
    String name;
    String icon;
    String star;
    String planet;
    String fullImgPath;

    Rasis({
        required this.id,
        required this.name,
        required this.icon,
        required this.star,
        required this.planet,
        required this.fullImgPath,
    });

    factory Rasis.fromJson(Map<String, dynamic> json) => Rasis(
        id: json["id"],
        name: json["name"],
        icon: json["icon"],
        star: json["star"],
        planet: json["planet"],
        fullImgPath: json["FullImgPath"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "icon": icon,
        "star": star,
        "planet": planet,
        "FullImgPath": fullImgPath,
    };
}

class Starandgod {
    String star;
    String god;
    String image;
    String temples;

    Starandgod({
        required this.star,
        required this.god,
        required this.image,
        required this.temples,
    });

    factory Starandgod.fromJson(Map<String, dynamic> json) => Starandgod(
        star: json["star"],
        god: json["god"],
        image: json["image"],
        temples: json["temples"],
    );

    Map<String, dynamic> toJson() => {
        "star": star,
        "god": god,
        "image": image,
        "temples": temples,
    };
}


