import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../models/home/Collegelistmodal.dart';

// class Collegeprovider extends ChangeNotifier {
//   static const String _folder = '';
//   String trendingNewsCategory = 'modern_medicine';
//   CollegeResponse? collegedata;
//   bool CollegedataLoading = false;

//   Future<void> changeTrendingnewsCategory(String categoryValue) async {
//     if (trendingNewsCategory == categoryValue) return;
//     trendingNewsCategory = categoryValue;
//     notifyListeners();
//     // await fetchByCategory(trendingNewsCategory);
//   }

//   Future<void> loadAndParse() async {
//     if (CollegedataLoading) {
//       return;
//     }

//     CollegedataLoading = true;
//     notifyListeners();

//     try {
//       print(_folder);
//       final String jsonString =
//           await rootBundle.loadString('assets/json/tncollegelist.json');

//       final jsonData = json.decode(jsonString);
//       collegedata = CollegeResponse.fromJson(jsonData);
//     } catch (e) {
//       throw Exception('Missing or unreadable asset: ${_folder}');
//     } finally {
//       CollegedataLoading = false;
//       notifyListeners();
//     }
//   }

// }

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Collegeprovider extends ChangeNotifier {
  static const String _assetPath = 'assets/json/tncollegelist.json';

  String trendingNewsCategory = 'modern_medicine';

  CollegeResponse? collegedata;

  bool CollegedataLoading = false;
  String? collegeDataError;

  Future<void> changeTrendingnewsCategory(
    String categoryValue,
  ) async {
    print(categoryValue);
    if (trendingNewsCategory == categoryValue) return;

    trendingNewsCategory = categoryValue;
    notifyListeners();
  }

  Future<void> loadAndParse() async {
    if (CollegedataLoading) return;

    CollegedataLoading = true;
    collegeDataError = null;
    notifyListeners();

    try {
      debugPrint('Loading college data from: $_assetPath');

      final String jsonString = await rootBundle.loadString(_assetPath);

      if (jsonString.trim().isEmpty) {
        throw const FormatException(
          'College JSON file is empty',
        );
      }

      final dynamic jsonData = jsonDecode(jsonString);

      if (jsonData is! Map<String, dynamic>) {
        throw const FormatException(
          'Invalid college JSON structure',
        );
      }

      collegedata = CollegeResponse.fromJson(jsonData);

      print(collegedata!.arts.length);
      print(collegedata!.ayush.length);
      print(collegedata!.dentalcollege.length);
      print(collegedata!.engineering.length);
      print(collegedata!.mbbs.length);
      print(collegedata!.modern_medicine.length);
      print(collegedata!.nursing.length);
      print(collegedata!.pharmacy.length);

      debugPrint('College data loaded successfully');
    } on FlutterError catch (e, stackTrace) {
      collegedata = null;
      collegeDataError = 'Asset file not found: $_assetPath';

      debugPrint('Flutter asset error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } on FormatException catch (e, stackTrace) {
      collegedata = null;
      collegeDataError = 'Invalid JSON data: ${e.message}';

      debugPrint('JSON parsing error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } catch (e, stackTrace) {
      collegedata = null;
      collegeDataError = 'Unable to load college data';

      debugPrint('College data error: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      CollegedataLoading = false;
      notifyListeners();
    }
  }
}
