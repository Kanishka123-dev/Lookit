import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Core/res/AppStyle.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:makkalcalendar/views/Creatersection/CreaterForm.dart';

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
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final primaryText = isDark ? Colors.white : Colors.black;
          final secondaryText = isDark ? Colors.white70 : Colors.black54;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return Scaffold(
            backgroundColor: bgColor,
            // appBar: AppBar(
            //     backgroundColor: Colors.white,
            //     title: Text(
            //       ,
            //       style: AppStyle.textStyleSemiBold
            //           .copyWith(fontSize: 16, color: AppColor.colorBlack),
            //     ),
            //     leading: IconButton(
            //       onPressed: () {
            //         navigatePop(context);
            //       },
            //       icon: Image.asset(AppImage.lookitnavback,
            //           height: 24, width: 24),
            //     )),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    SizedBox(
                      height: 30,
                    ),
                    CommonAppBar(
                      title: "Unit Converter",
                      onBack: () {
                        navigatePop(context);
                      },
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    DropdownButtonFormField2<String>(
                      value: _category,
                      decoration: InputDecoration(
                        // label: Text("Mobile Number"),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(color: highlihtColor),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 184, 0, 0),
                            width: 1.5, // full visible border
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 184, 0, 0),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(
                            color: Color(0xFF9700B8),
                          ),
                        ),
                      ),
                      style: TextStyle(color: TextColor),
                      items: _categories.keys
                          .map((cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat,
                                  style: TextStyle(color: TextColor))))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _category = val!;
                          _fromUnit = _categories[_category]!.first;
                          _toUnit = _categories[_category]![1];
                        });
                      },
                      dropdownStyleData: _dropdownStyle(boxColor),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _valueController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: TextColor),
                      decoration: InputDecoration(
                          // label: Text("Mobile Number"),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: BorderSide(color: highlihtColor),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 184, 0, 0),
                              width: 1.5, // full visible border
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 184, 0, 0),
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(6),
                            borderSide: const BorderSide(
                              color: Color(0xFF9700B8),
                            ),
                          ),
                          hintText: 'Please enter your Value',
                          hintStyle: TextStyle(fontSize: 12, color: TextColor),
                          isDense: true,
                          counterText: "", // 🔥 hide 0/10
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 15,
                            horizontal: 5,
                          )),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField2<String>(
                            value: _fromUnit,
                            style: TextStyle(color: TextColor),
                            dropdownStyleData: _dropdownStyle(boxColor),
                            buttonStyleData: const ButtonStyleData(
                              padding: EdgeInsets.symmetric(horizontal: 0),
                            ),
                            iconStyleData: const IconStyleData(
                              iconSize: 18,
                            ),
                            decoration: InputDecoration(
                                // label: Text("Mobile Number"),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: highlihtColor),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color.fromARGB(255, 184, 0, 0),
                                    width: 1.5, // full visible border
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color.fromARGB(255, 184, 0, 0),
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF9700B8),
                                  ),
                                ),
                                labelText: "From",
                                labelStyle: TextStyle(color: TextColor)),
                            items: _categories[_category]!
                                .map((u) =>
                                    DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _fromUnit = val!),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: DropdownButtonFormField2<String>(
                            value: _toUnit,
                            buttonStyleData: const ButtonStyleData(
                              padding: EdgeInsets.symmetric(horizontal: 0),
                            ),
                            iconStyleData: const IconStyleData(
                              iconSize: 18,
                            ),
                            items: _categories[_category]!
                                .map((u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u,
                                        style: TextStyle(
                                            color: TextColor, fontSize: 12))))
                                .toList(),
                            onChanged: (val) => setState(() => _toUnit = val!),
                            dropdownStyleData: _dropdownStyle(boxColor),
                            decoration: InputDecoration(
                                // label: Text("Mobile Number"),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: BorderSide(color: highlihtColor),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color.fromARGB(255, 184, 0, 0),
                                    width: 1.5, // full visible border
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color.fromARGB(255, 184, 0, 0),
                                    width: 1.5,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(6),
                                  borderSide: const BorderSide(
                                    color: Color(0xFF9700B8),
                                  ),
                                ),
                                labelText: "To",
                                labelStyle: TextStyle(color: TextColor)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    commonButton(
                        context: context,
                        text: "Convert",
                        onTap: () {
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
                        }),
                    const SizedBox(height: 30),
                    if (_result.isNotEmpty)
                      Container(
                        height: MediaQuery.of(context).size.width * 0.25,
                        width: MediaQuery.of(context).size.width * 0.85,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF820093),
                              Color(0xFFD414F5),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(0.5), // Border thickness
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: boxColor, // or Colors.white
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              _result,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: TextColor,
                              ),
                            ),
                          ),
                        ),
                      )
                  ],
                ),
              ),
            ),
          );
        });
  }
}

InputDecoration _decoration() {
  return const InputDecoration(
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColor.colorGray, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColor.colorbordercolor, width: 1),
    ),
    errorBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: AppColor.colorRed, width: 1),
    ),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(vertical: 5, horizontal: 1),
  );
}

DropdownStyleData _dropdownStyle(Color boxcolor) {
  return DropdownStyleData(
    maxHeight: 300,
    // elevation: 4,
    decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: boxcolor,
        border: Border.all(width: 1, color: AppColor.colorbordercolor)),
    offset: const Offset(-20, 0),
    scrollbarTheme: ScrollbarThemeData(
      radius: const Radius.circular(40),
      thickness: MaterialStateProperty.all(6),
      thumbVisibility: MaterialStateProperty.all(true),
    ),
  );
}
