import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({Key? key}) : super(key: key);

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final ScreenshotController _screenshotController = ScreenshotController();
  final GlobalKey<FlipCardState> _cardKey = GlobalKey<FlipCardState>();

  double? _bmi;
  String _category = "";
  Color _categoryColor = Colors.grey;
  String _bmiImage = "assets/bmi_placeholder.png"; // add placeholder

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print("Widget tree built!");
      AdMobHelper.loadInterstitialarticle();
    });
  }

  void _calculateBMI() async {
    final double? height = double.tryParse(_heightController.text);
    final double? weight = double.tryParse(_weightController.text);

    if (height == null || weight == null || height <= 0 || weight <= 0) {
      setState(() {
        _bmi = null;
        _category = "Please enter valid values!";
        _categoryColor = Colors.red;
        _bmiImage = "assets/bmi_placeholder.png";
      });
      return;
    }

    double heightInMeters = height / 100;
    double bmi = weight / (heightInMeters * heightInMeters);

    String category;
    Color categoryColor;
    String imagePath;

    if (bmi < 18.5) {
      category = "Underweight";
      categoryColor = Colors.blue;
      imagePath = "assets/bmi_under.png";
    } else if (bmi < 24.9) {
      category = "Normal";
      categoryColor = Colors.green;
      imagePath = "assets/bmi_normal.png";
    } else if (bmi < 29.9) {
      category = "Overweight";
      categoryColor = Colors.orange;
      imagePath = "assets/bmi_over.png";
    } else {
      category = "Obese";
      categoryColor = Colors.red;
      imagePath = "assets/bmi_obese.png";
    }

    setState(() {
      _bmi = bmi;
      _category = category;
      _categoryColor = categoryColor;
      _bmiImage = imagePath;
    });

    // Flip twice for animation
    Future.delayed(const Duration(seconds: 8), () async {
      _cardKey.currentState?.toggleCard();
      // await Future.delayed(const Duration(seconds: 1));
      // _cardKey.currentState?.toggleCard();
      // await Future.delayed(const Duration(seconds: 1));
      // _cardKey.currentState?.toggleCard();
    });
  }

  Future<void> _shareResult() async {
    final image = await _screenshotController.capture();
    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      final imagePath = await File('${directory.path}/bmi_result.png').create();
      await imagePath.writeAsBytes(image);

      await Share.shareXFiles(
        [XFile(imagePath.path)],
        text: "📊 BMI கணிப்பு முடிவு\n"
            "உயரம்: ${_heightController.text} cm, எடை: ${_weightController.text} kg\n"
            "BMI: ${_bmi?.toStringAsFixed(1)} ($_category)\n\n"
            "👉 மேலும் தெரிந்துகொள்ள Lookit ஐ பதிவிறக்கவும்:\n"
            "${Constants.playStoreURL}\n\n",
      );
    }
  }

  Future<String> imagestring() async {
    String imagePath;
    if (_bmi! < 18.5) {
      imagePath = "assets/images/lookithome/fuel/underwight.webp";
    } else if (_bmi! < 24.9) {
      imagePath = "assets/images/lookithome/fuel/normal.webp";
    } else if (_bmi! < 29.9) {
      imagePath = "assets/images/lookithome/fuel/overweight.webp";
    } else {
      imagePath = "assets/images/lookithome/fuel/obuse.webp";
    }
    return imagePath;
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
            //       "BMI Calculator",
            //       style: GoogleFonts.anekTamil(
            //           fontSize: 18,
            //           fontWeight: FontWeight.w600,
            //           color: AppColor.colorBlack),
            //     ),
            //     leading: IconButton(
            //       onPressed: () {
            //         AdMobHelper.showInterstitialarticlesection();
            //         navigatePop(context);
            //       },
            //       icon: Image.asset(AppImage.lookitnavback, height: 24, width: 24),
            //     )),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SizedBox(
                    height: 30,
                  ),
                  CommonAppBar(
                    title: "BMI Calculator",
                    onBack: () {
                      navigatePop(context);
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text(
                    "Enter your details",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: TextColor),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _heightController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: TextColor),
                    maxLength: 3,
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
                        hintText: 'Please enter your Height (cm)',
                        // labelText: "Height (cm)",
                        prefixIcon: Icon(
                          Icons.height,
                          color: highlihtColor,
                        ),
                        hintStyle: TextStyle(fontSize: 12, color: TextColor),
                        isDense: true,
                        counterText: "", // 🔥 hide 0/10
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 5,
                          horizontal: 2,
                        )),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: TextColor),
                    maxLength: 3,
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

                      hintText: 'Please enter your Weight (kg)',

                      prefixIcon:
                          Icon(Icons.monitor_weight, color: highlihtColor),
                      hintStyle: TextStyle(fontSize: 12, color: TextColor),
                      isDense: true,
                      counterText: "", // 🔥 hide 0/10
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 5,
                        horizontal: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () {
                      if (_heightController.text.isEmpty ||
                          _weightController.text.isEmpty) {
                        customAlertPopupcolorful(
                            context,
                            "Alert",
                            "Details Missing",
                            "Please enter your height and weight",
                            "OK",
                            (context) => null);
                      }
                      _calculateBMI();
                    },
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Color(0xFF820093),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          "Calculate BMI",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (_bmi != null) ...[
                    Screenshot(
                      controller: _screenshotController,
                      child: GestureDetector(
                        onTap: () => _cardKey.currentState?.toggleCard(),
                        child: FlipCard(
                          key: _cardKey,
                          flipOnTouch: false,
                          front: Container(
                            // height: 220,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 250,
                                  child: SfRadialGauge(
                                    axes: <RadialAxis>[
                                      RadialAxis(
                                        minimum: 10,
                                        maximum: 40,
                                        interval: 5, // custom interval marks
                                        showTicks: true,
                                        showLabels: true,

                                        axisLabelStyle: GaugeTextStyle(
                                          color: TextColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        ranges: <GaugeRange>[
                                          GaugeRange(
                                            startValue: 10,
                                            endValue: 18.4,
                                            color: Colors.blue,
                                            label: 'Underweight',
                                            sizeUnit: GaugeSizeUnit.factor,
                                            labelStyle: GaugeTextStyle(
                                                color: TextColor, fontSize: 12),
                                          ),
                                          GaugeRange(
                                              startValue: 18.5,
                                              endValue: 25,
                                              color: Colors.green,
                                              labelStyle: GaugeTextStyle(
                                                  color: TextColor,
                                                  fontSize: 12),
                                              label: 'Normal'),
                                          GaugeRange(
                                              startValue: 25.1,
                                              endValue: 29.9,
                                              color: Colors.orange,
                                              labelStyle: GaugeTextStyle(
                                                  color: TextColor,
                                                  fontSize: 12),
                                              label: 'Overweight'),
                                          GaugeRange(
                                              startValue: 30,
                                              endValue: 40,
                                              color: Colors.red,
                                              labelStyle: GaugeTextStyle(
                                                  color: TextColor,
                                                  fontSize: 12),
                                              label: 'Obese'),
                                        ],
                                        pointers: <GaugePointer>[
                                          NeedlePointer(
                                            value: _bmi!,
                                            enableAnimation:
                                                true, // enable animation
                                            animationType: AnimationType
                                                .ease, // smooth animation
                                            animationDuration: 5000,
                                          ),
                                          // enable animation
                                        ],
                                        // annotations: <GaugeAnnotation>[
                                        //   GaugeAnnotation(
                                        //     widget: Text(
                                        //       _bmi.floor(5),
                                        //       style: const TextStyle(
                                        //           fontSize: 20,
                                        //           fontWeight: FontWeight.bold),
                                        //     ),
                                        //     angle: 90,
                                        //     positionFactor: 0.5,
                                        // )
                                        // ],
                                      )
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                // Text(
                                //   "Status: $_message",
                                //   style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                // ),
                              ],
                            ),
                          ),
                          back: Container(
                            height: 220,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: _categoryColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: FutureBuilder<String>(
                              future: imagestring(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                } else if (snapshot.hasError) {
                                  return const Center(
                                      child: Text("Error loading image"));
                                } else {
                                  return Row(
                                    children: [
                                      Image.asset(
                                        snapshot.data!,
                                        height: 150,
                                        width: 150,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(width: 16),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "BMI: ${_bmi?.toStringAsFixed(2)}",
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: _categoryColor,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            _category,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500,
                                              color: _categoryColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    commonButton(
                      context: context,
                      text: "பகிரவும்",
                      onTap: () async {
                        _shareResult();
                      },
                    )
                  ],
                ],
              ),
            ),
          );
        });
  }
}
