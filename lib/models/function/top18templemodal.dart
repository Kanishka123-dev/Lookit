import 'dart:convert';
import 'package:flutter/material.dart';

class KovilInfo {
  final String kovilName;
  final List<String> kovilDescription;

  KovilInfo({required this.kovilName, required this.kovilDescription});

  factory KovilInfo.fromJson(Map<String, dynamic> json) {
    return KovilInfo(
      kovilName: json['kovilname'] as String,
      kovilDescription: List<String>.from(json['kovildescription']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kovilname': kovilName,
      'kovildescription': kovilDescription,
    };
  }
}

class Kovilmenulist {
  final String title;
  final String mainImage;
  final String backImage;
  final String object;

  Kovilmenulist({
    required this.title,
    required this.mainImage,
    required this.backImage,
    required this.object,
  });

  factory Kovilmenulist.fromJson(Map<String, dynamic> json) {
    return Kovilmenulist(
      title: json['title'],
      mainImage: json['main_image'],
      backImage: json['back_image'],
      object: json['object'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'main_image': mainImage,
      'back_image': backImage,
      'object': object,
    };
  }
}
