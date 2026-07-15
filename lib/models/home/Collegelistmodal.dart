import 'package:makkalcalendar/core/utils/Support.dart';

class CollegeResponse {
  final List<GovtCollegeModernMedicine> modern_medicine;
  final List<PharmacyCollege> pharmacy;
  // final List<GovCollegeDentalPhysio> dental_physio;
  final List<MbbsCollege> mbbs;
  final List<NursingCollege> nursing;
  final List<GovtCollegeAyush> ayush;
  final List<ArtscollegeCollege> arts;
  final List<TnseaCollegeElement> engineering;
  final List<DentalCollege> dentalcollege;

  CollegeResponse({
    required this.modern_medicine,
    required this.pharmacy,
    // required this.dental_physio,
    required this.mbbs,
    required this.nursing,
    required this.ayush,
    required this.arts,
    required this.engineering,
    required this.dentalcollege,
  });

  factory CollegeResponse.fromJson(Map<String, dynamic> json) {
    return CollegeResponse(
      modern_medicine: (json['Modernmedicinecollege'] as List? ?? [])
          .map((e) => GovtCollegeModernMedicine.fromJson(e))
          .toList(),
      pharmacy: (json['pharmacycollege'] as List)
          .map((e) => PharmacyCollege.fromJson(e))
          .toList(),
      // dental_physio: (json[''] as List? ?? [])
      //     .map((e) => GovCollegeDentalPhysio.fromJson(e))
      //     .toList(),
      mbbs: (json['mbbscollege'] as List? ?? [])
          .map((e) => MbbsCollege.fromJson(e))
          .toList(),
      nursing: (json['nursingcollege'] as List? ?? [])
          .map((e) => NursingCollege.fromJson(e))
          .toList(),
      ayush: (json['ayushcollege'] as List? ?? [])
          .map((e) => GovtCollegeAyush.fromJson(e))
          .toList(),
      arts: (json['artscolleges'] as List? ?? [])
          .map((e) => ArtscollegeCollege.fromJson(e))
          .toList(),
      engineering: (json['tnengg-colleges'] as List? ?? [])
          .map((e) => TnseaCollegeElement.fromJson(e))
          .toList(),
      dentalcollege: (json['Dentalcolleges'] as List? ?? [])
          .map((e) => DentalCollege.fromJson(e))
          .toList(),
    );
  }
}

class DentalCollege {
  String? rank;
  String? college;
  String? district;
  String? fees;
  String? stream;
  String? rating;
  String? ranking;

  DentalCollege({
    this.rank,
    this.college,
    this.district,
    this.fees,
    this.stream,
    this.rating,
    this.ranking,
  });

  factory DentalCollege.fromJson(Map<String, dynamic> json) => DentalCollege(
        rank: formatResponseData(json["rank"].toString()),
        college: formatResponseData(json["college"].toString()),
        district: formatResponseData(json["district"].toString()),
        fees: formatResponseData(json["fees"].toString()),
        stream: formatResponseData(json["stream"].toString()),
        rating: formatResponseData(json["rating"].toString()),
        ranking: formatResponseData(json["ranking"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "rank": rank,
        "college": college,
        "district": district,
        "fees": fees,
        "stream": stream,
        "rating": rating,
        "ranking": ranking,
      };
}

class TnseaCollegeElement {
  String? sno;
  String? tncaCode;
  String? collegeName;
  String? address;
  String? pageNo;

  TnseaCollegeElement({
    this.sno,
    this.tncaCode,
    this.collegeName,
    this.address,
    this.pageNo,
  });

  factory TnseaCollegeElement.fromJson(Map<String, dynamic> json) =>
      TnseaCollegeElement(
        sno: formatResponseData(json["sno"].toString()),
        tncaCode: formatResponseData(json["tnca_code"].toString()),
        collegeName: formatResponseData(json["college_name"].toString()),
        address: formatResponseData(json["address"].toString()),
        pageNo: formatResponseData(json["page_no"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "sno": sno,
        "tnca_code": tncaCode,
        "college_name": collegeName,
        "address": address,
        "page_no": pageNo,
      };
}

class PharmacyCollege {
  String? rank;
  String? college;
  String? district;
  String? fees;
  String? stream;
  String? rating;
  String? ranking;

  PharmacyCollege({
    this.rank,
    this.college,
    this.district,
    this.fees,
    this.stream,
    this.rating,
    this.ranking,
  });

  factory PharmacyCollege.fromJson(Map<String, dynamic> json) =>
      PharmacyCollege(
        rank: formatResponseData(json["rank"].toString()),
        college: formatResponseData(json["college"].toString()),
        district: formatResponseData(json["district"].toString()),
        fees: formatResponseData(json["fees"].toString()),
        stream: formatResponseData(json["stream"].toString()),
        rating: formatResponseData(json["rating"].toString()),
        ranking: formatResponseData(json["ranking"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "rank": rank,
        "college": college,
        "district": district,
        "fees": fees,
        "stream": stream,
        "rating": rating,
        "ranking": ranking,
      };
}

class NursingCollege {
  String? rank;
  String? college;
  String? district;
  String? fees;
  String? stream;
  String? rating;
  String? ranking;

  NursingCollege({
    this.rank,
    this.college,
    this.district,
    this.fees,
    this.stream,
    this.rating,
    this.ranking,
  });

  factory NursingCollege.fromJson(Map<String, dynamic> json) => NursingCollege(
        rank: formatResponseData(json["rank"].toString()),
        college: formatResponseData(json["college"].toString()),
        district: formatResponseData(json["district"].toString()),
        fees: formatResponseData(json["fees"].toString()),
        stream: formatResponseData(json["stream"].toString()),
        rating: formatResponseData(json["rating"].toString()),
        ranking: formatResponseData(json["ranking"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "rank": rank,
        "college": college,
        "district": district,
        "fees": fees,
        "stream": stream,
        "rating": rating,
        "ranking": ranking,
      };
}

class ArtscollegeCollege {
  String? name;
  String? place;
  String? district;
  String? established;

  ArtscollegeCollege({
    this.name,
    this.place,
    this.district,
    this.established,
  });

  factory ArtscollegeCollege.fromJson(Map<String, dynamic> json) =>
      ArtscollegeCollege(
        name: formatResponseData(json["name"].toString()),
        place: formatResponseData(json["place"].toString()),
        district: formatResponseData(json["district"].toString()),
        established: formatResponseData(json["established"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "place": place,
        "district": district,
        "established": established,
      };
}

class GovtCollegeModernMedicine {
  String? code;
  String? college;
  String? location;
  String? district;
  String? year;
  String? seats;
  String? stream;

  GovtCollegeModernMedicine({
    this.code,
    this.college,
    this.location,
    this.district,
    this.year,
    this.seats,
    this.stream,
  });

  factory GovtCollegeModernMedicine.fromJson(Map<String, dynamic> json) =>
      GovtCollegeModernMedicine(
        code: formatResponseData(json["code"].toString()),
        college: formatResponseData(json["college"].toString()),
        location: formatResponseData(json["location"].toString()),
        district: formatResponseData(json["district"].toString()),
        year: formatResponseData(json["year"].toString()),
        seats: formatResponseData(json["seats"].toString()),
        stream: formatResponseData(json["stream"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "college": college,
        "location": location,
        "district": district,
        "year": year,
        "seats": seats,
        "stream": stream,
      };
}

class EngineeringCollege {
  String? sno;
  String? tncaCode;
  String? collegeName;
  String? address;
  String? pageNo;

  EngineeringCollege({
    this.sno,
    this.tncaCode,
    this.collegeName,
    this.address,
    this.pageNo,
  });

  factory EngineeringCollege.fromJson(Map<String, dynamic> json) =>
      EngineeringCollege(
        sno: formatResponseData(json["sno"].toString()),
        tncaCode: formatResponseData(json["tnca_code"].toString()),
        collegeName: formatResponseData(json["college_name"].toString()),
        address: formatResponseData(json["address"].toString()),
        pageNo: formatResponseData(json["page_no"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "sno": sno,
        "tnca_code": tncaCode,
        "college_name": collegeName,
        "address": address,
        "page_no": pageNo,
      };
}

class GovtCollegeAyush {
  String? code;
  String? college;
  String? location;
  String? district;
  String? year;
  String? seats;
  String? stream;

  GovtCollegeAyush({
    this.code,
    this.college,
    this.location,
    this.district,
    this.year,
    this.seats,
    this.stream,
  });

  factory GovtCollegeAyush.fromJson(Map<String, dynamic> json) =>
      GovtCollegeAyush(
        code: formatResponseData(json["code"].toString()),
        college: formatResponseData(json["college"].toString()),
        location: formatResponseData(json["location"].toString()),
        district: formatResponseData(json["district"].toString()),
        year: formatResponseData(json["year"].toString()),
        seats: formatResponseData(json["seats"].toString()),
        stream: formatResponseData(json["stream"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "college": college,
        "location": location,
        "district": district,
        "year": year,
        "seats": seats,
        "stream": stream,
      };
}

class GovCollegeDentalPhysio {
  String? code;
  String? college;
  String? location;
  String? district;
  String? year;
  String? seats;
  String? stream;

  GovCollegeDentalPhysio({
    this.code,
    this.college,
    this.location,
    this.district,
    this.year,
    this.seats,
    this.stream,
  });

  factory GovCollegeDentalPhysio.fromJson(Map<String, dynamic> json) =>
      GovCollegeDentalPhysio(
        code: formatResponseData(json["code"].toString()),
        college: formatResponseData(json["college"].toString()),
        location: formatResponseData(json["location"].toString()),
        district: formatResponseData(json["district"].toString()),
        year: formatResponseData(json["year"].toString()),
        seats: formatResponseData(json["seats"].toString()),
        stream: formatResponseData(json["stream"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "code": code,
        "college": college,
        "location": location,
        "district": district,
        "year": year,
        "seats": seats,
        "stream": stream,
      };
}

class MbbsCollege {
  String? slNo;
  String? course;
  String? state;
  String? college;
  String? district;
  String? university;
  String? management;
  String? inspectionYear;
  String? seats;
  String? lopDate;

  MbbsCollege({
    this.slNo,
    this.course,
    this.state,
    this.college,
    this.district,
    this.university,
    this.management,
    this.inspectionYear,
    this.seats,
    this.lopDate,
  });

  factory MbbsCollege.fromJson(Map<String, dynamic> json) => MbbsCollege(
        slNo: formatResponseData(json["slNo"].toString()),
        course: formatResponseData(json["course"].toString()),
        state: formatResponseData(json["state"].toString()),
        college: formatResponseData(json["college"].toString()),
        district: formatResponseData(json["district"].toString()),
        university: formatResponseData(json["university"].toString()),
        management: formatResponseData(json["management"].toString()),
        inspectionYear: formatResponseData(json["inspectionYear"].toString()),
        seats: formatResponseData(json["seats"].toString()),
        lopDate: formatResponseData(json["lopDate"].toString()),
      );

  Map<String, dynamic> toJson() => {
        "slNo": slNo,
        "course": course,
        "state": state,
        "college": college,
        "district": district,
        "university": university,
        "management": management,
        "inspectionYear": inspectionYear,
        "seats": seats,
        "lopDate": lopDate,
      };
}
