import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';

class Aboutapp extends StatefulWidget {
  String strName;
  String strType;

  Aboutapp({Key? key, required this.strName, required this.strType})
      : super(key: key);

  @override
  _AboutappState createState() => _AboutappState();
}

class _AboutappState extends State<Aboutapp> {
  bool isloading = false;
  FaqSection? faqSection;
  AboutSection? aboutSection;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ================= LOAD JSON =================
  Future<void> loadData() async {
    setState(() {
      isloading = true;
    });
    final jsonString =
        await rootBundle.loadString('assets/json/extraJson/aboutapp.json');
    final aboutapp = jsonDecode(jsonString);
    if (widget.strType == "faq") {
      setState(() {
        faqSection = FaqSection.fromJson(aboutapp[widget.strType]);
      });
    } else if (widget.strType == "aboutlookit") {
      setState(() {
        aboutSection = AboutSection.fromJson(aboutapp[widget.strType]);
      });
    } else if (widget.strType == "aboutmakkalnaatkaatti") {
      setState(() {
        aboutSection = AboutSection.fromJson(aboutapp[widget.strType]);
      });
    }

    setState(() {
      isloading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.colorwhite,
      appBar: AppBar(
        backgroundColor: AppColor.colorwhite,
        title: Text(
          widget.strName,
          style: GoogleFonts.anekTamil(
              fontSize: 15,
              color: AppColor.colorBlack,
              fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          icon: Image.asset(
            AppImage.lookitnavback,
            height: 24,
            width: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          if (widget.strType == "aboutmakkalnaatkaatti" ||
              widget.strType == "aboutlookit") ...[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                        height: 60,
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(vertical: 5),
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                            color: Color(0xFFEEDBFF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColor.colorPrimary.withOpacity(0.5),
                                width: 1)),
                        child: Center(
                          child: Text(
                            "${widget.strName}",
                            style: GoogleFonts.anekTamil(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: AppColor.colorPrimary),
                          ),
                        )),
                    aboutSection != null
                        ? formatPagedstarlines(aboutSection!.description)
                        : SizedBox(),
                  ],
                ),
              ),
            ),
          ],
          faqSection != null
              ? Expanded(
                  child: ListView.builder(
                    itemCount: faqSection!.questions.length,
                    itemBuilder: (context, index) {
                      final faqItem = faqSection!.questions[index];

                      return GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                              context: context,
                              builder: (_) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: AppColor.colorwhite,
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(15),
                                      topRight: Radius.circular(15),
                                    ),
                                  ),
                                  // height:
                                  // MediaQuery.of(context).size.height * 0.3,
                                  padding: EdgeInsets.all(15),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  faqItem.question,
                                                  style: GoogleFonts.anekTamil(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          AppColor.colorBlack),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Image.asset(
                                                  AppImage.lookitnavcancel,
                                                  height: 20,
                                                  width: 20,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                          child: Divider(
                                            color: AppColor.colorbordercolor,
                                          ),
                                        ),
                                        Text(
                                          faqItem.answer,
                                          style: GoogleFonts.anekTamil(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: AppColor.colorBlack),
                                        ),
                                        SizedBox(
                                          height: 50,
                                        )
                                      ],
                                    ),
                                  ),
                                );
                              });
                        },
                        child: Container(
                          margin:
                              EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                          padding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          decoration: BoxDecoration(
                            color: AppColor.colorboxcolor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColor.colorbordercolor,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "${faqItem.question}",
                                  style: GoogleFonts.anekTamil(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColor.colorBlack),
                                ),
                              ),
                              Icon(Icons.arrow_forward_ios,
                                  size: 16, color: AppColor.colorBlack),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              : SizedBox(),
        ],
      ),
    );
  }
}

formatPagedstarlines(String content) {
  List<String> paragraphs = content.split('.');
  return Container(
    width: double.maxFinite,
    margin: EdgeInsets.only(),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: paragraphs.map((para) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.star,
                  color: Color(0xFF9D3400),
                  size: 20,
                ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Text(
                    '${para.trim()}.',
                    style: GoogleFonts.anekTamil(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColor.colorBlack),
                    textAlign: TextAlign.left,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    ),
  );
}

class AboutSection {
  final String title;
  final String description;

  AboutSection({
    required this.title,
    required this.description,
  });

  factory AboutSection.fromJson(Map<String, dynamic> json) {
    return AboutSection(
      title: json['title']?.toString() ?? "",
      description: json['description']?.toString() ?? "",
    );
  }
}

class FaqSection {
  final String title;
  final List<FaqItem> questions;

  FaqSection({
    required this.title,
    required this.questions,
  });

  factory FaqSection.fromJson(Map<String, dynamic> json) {
    return FaqSection(
      title: json['title']?.toString() ?? "",
      questions: (json['questions'] as List? ?? [])
          .map((e) => FaqItem.fromJson(e))
          .toList(),
    );
  }
}

class FaqItem {
  final String question;
  final String answer;

  FaqItem({
    required this.question,
    required this.answer,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      question: json['question']?.toString() ?? "",
      answer: json['answer']?.toString() ?? "",
    );
  }
}

class RetryInternetView extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onRetry;

  const RetryInternetView({
    super.key,
    required this.onRetry,
    this.title = "No Internet Connection",
    this.description = "Please check your internet connection and try again.",
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔥 Lottie animation
            Lottie.asset(
              'assets/lottie/no_internet.json',
              height: 220,
              repeat: true,
            ),

            const SizedBox(height: 20),

            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 24),

            // Retry Button
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
