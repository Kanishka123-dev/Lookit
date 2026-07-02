import 'package:flutter/material.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({Key? key}) : super(key: key);

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController _valueController = TextEditingController();
  String _category = "Length";
  String _fromUnit = "";
  String _toUnit = "";
  String _result = "";

  // Units list per category
  final Map<String, List<String>> _categories = {
    "Length": [
      "Meters",
      "Kilometers",
      "Centimeters",
      "Millimeters",
      "Inches",
      "Feet",
      "Yards",
      "Miles"
    ],
    "Weight": ["Kilograms", "Grams", "Pounds", "Ounces", "Tonnes"],
    "Temperature": ["Celsius", "Fahrenheit", "Kelvin"],
  };

  @override
  void initState() {
    super.initState();
    _fromUnit = _categories[_category]!.first;
    _toUnit = _categories[_category]![1];
  }

  void _convert() {
    final double? inputValue = double.tryParse(_valueController.text);
    if (inputValue == null) {
      setState(() {
        _result = "Please enter a valid number!";
      });
      return;
    }

    double convertedValue =
        _convertUnits(inputValue, _fromUnit, _toUnit, _category);

    setState(() {
      _result =
          "$inputValue $_fromUnit = ${convertedValue.toStringAsFixed(3)} $_toUnit";
    });
  }

  double _convertUnits(double value, String from, String to, String category) {
    if (category == "Length") {
      // Convert everything to meters first
      double meters;
      switch (from) {
        case "Kilometers":
          meters = value * 1000;
          break;
        case "Centimeters":
          meters = value / 100;
          break;
        case "Millimeters":
          meters = value / 1000;
          break;
        case "Inches":
          meters = value * 0.0254;
          break;
        case "Feet":
          meters = value * 0.3048;
          break;
        case "Yards":
          meters = value * 0.9144;
          break;
        case "Miles":
          meters = value * 1609.34;
          break;
        default: // Meters
          meters = value;
      }

      // Convert meters → target unit
      switch (to) {
        case "Kilometers":
          return meters / 1000;
        case "Centimeters":
          return meters * 100;
        case "Millimeters":
          return meters * 1000;
        case "Inches":
          return meters / 0.0254;
        case "Feet":
          return meters / 0.3048;
        case "Yards":
          return meters / 0.9144;
        case "Miles":
          return meters / 1609.34;
        default:
          return meters;
      }
    }

    if (category == "Weight") {
      // Convert everything to kilograms first
      double kg;
      switch (from) {
        case "Grams":
          kg = value / 1000;
          break;
        case "Pounds":
          kg = value * 0.453592;
          break;
        case "Ounces":
          kg = value * 0.0283495;
          break;
        case "Tonnes":
          kg = value * 1000;
          break;
        default: // Kilograms
          kg = value;
      }

      // Convert kilograms → target unit
      switch (to) {
        case "Grams":
          return kg * 1000;
        case "Pounds":
          return kg / 0.453592;
        case "Ounces":
          return kg / 0.0283495;
        case "Tonnes":
          return kg / 1000;
        default:
          return kg;
      }
    }

    if (category == "Temperature") {
      double celsius;
      // Convert everything to Celsius
      switch (from) {
        case "Fahrenheit":
          celsius = (value - 32) * 5 / 9;
          break;
        case "Kelvin":
          celsius = value - 273.15;
          break;
        default:
          celsius = value;
      }

      // Convert Celsius → target unit
      switch (to) {
        case "Fahrenheit":
          return (celsius * 9 / 5) + 32;
        case "Kelvin":
          return celsius + 273.15;
        default:
          return celsius;
      }
    }

    return value; // fallback
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            "Unit Converter",
            style: AppStyle.textStyleSemiBold
                .copyWith(fontSize: 16, color: AppColor.colorBlack),
          ),
          leading: IconButton(
            onPressed: () {
              navigatePop(context);
            },
            icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
          )),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Category",
              ),
              items: _categories.keys
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _category = val!;
                  _fromUnit = _categories[_category]!.first;
                  _toUnit = _categories[_category]![1];
                });
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _valueController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Enter Value",
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _fromUnit,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "From",
                    ),
                    items: _categories[_category]!
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) => setState(() => _fromUnit = val!),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _toUnit,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: "To",
                    ),
                    items: _categories[_category]!
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (val) => setState(() => _toUnit = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.indigo,
              ),
              onPressed: () {
                if (_valueController.text.isEmpty) {
                  customAlertPopupcolorful(
                      context,
                      "Alert",
                      "Details Missing",
                      "Please enter your value to convert.",
                      "OK",
                      (context) => null);
                } else {
                  _convert();
                }
              },
              child: const Text("Convert"),
            ),
            const SizedBox(height: 30),
            if (_result.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.indigo.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _result,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
