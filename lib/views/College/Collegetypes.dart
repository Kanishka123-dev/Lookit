import 'package:flutter/material.dart';
import 'package:makkalcalendar/Providers/Collegeprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/home/Collegelistmodal.dart';
import 'package:makkalcalendar/views/College/Pharmacycollege.dart';
import 'package:makkalcalendar/views/College/DentalCollegeListPage.dart';
import 'package:makkalcalendar/views/College/Mbbscollegelist.dart';
import 'package:makkalcalendar/views/College/Enggcollegelist.dart';
import 'package:makkalcalendar/views/College/Artscollegelists.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';

class InstitutionsScreen extends StatefulWidget {
  const InstitutionsScreen({super.key});

  @override
  State<InstitutionsScreen> createState() => _InstitutionsScreenState();
}

class _InstitutionsScreenState extends State<InstitutionsScreen> {
  // List<CategoryTab> kCategories = [
  //   CategoryTab('Modern Medicine', "", Icons.local_hospital, "modern_medicine"),
  //   CategoryTab('Dental', "", Icons.medical_services, "dental_physio"),
  //   CategoryTab('AYUSH', "", Icons.eco, "ayush"),
  //   CategoryTab('MBBS', "", Icons.menu_book, "mbbs"),
  //   CategoryTab('Nursing', "", Icons.medication_liquid, "nursing"),
  //   CategoryTab('Pharmacy', "", Icons.local_pharmacy, "pharmacy"),
  //   CategoryTab('Arts', "", Icons.palette, "arts"),
  //   CategoryTab('Engineering', "", Icons.build, "engineering"),
  // ];

  List<CategoryTab> kCategories = [
    CategoryTab(
      'Modern Medicine',
      'நவீன மருத்துவம்',
      Icons.local_hospital,
      'modern_medicine',
    ),
    CategoryTab(
      'Dental',
      'பல் மருத்துவம்',
      Icons.medical_services,
      'dental_physio',
    ),
    CategoryTab(
      'AYUSH',
      'ஆயுஷ் மருத்துவம்',
      Icons.eco,
      'ayush',
    ),
    CategoryTab(
      'MBBS',
      'எம்.பி.பி.எஸ்',
      Icons.menu_book,
      'mbbs',
    ),
    CategoryTab(
      'Nursing',
      'செவிலியர் படிப்பு',
      Icons.medication_liquid,
      'nursing',
    ),
    CategoryTab(
      'Pharmacy',
      'மருந்தியல்',
      Icons.local_pharmacy,
      'pharmacy',
    ),
    CategoryTab(
      'Arts',
      'கலை மற்றும் அறிவியல்',
      Icons.palette,
      'arts',
    ),
    CategoryTab(
      'Engineering',
      'பொறியியல்',
      Icons.build,
      'engineering',
    ),
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<Collegeprovider>();

      provider.loadAndParse();
    });
  }

  void _onCategoryTap(String categoryValue) {
    final provider = context.read<Collegeprovider>();

    if (provider.trendingNewsCategory.toString() == categoryValue) {
      return;
    }

    provider.changeTrendingnewsCategory(categoryValue);

    final primaryController = PrimaryScrollController.maybeOf(context);

    if (primaryController != null && primaryController.hasClients) {
      primaryController.animateTo(
        primaryController.position.minScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    _scrollToSelectedArticleCategory(categoryValue);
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
              body: Consumer<Collegeprovider>(builder: (context, value, child) {
                if (value.CollegedataLoading) {
                  return Center(
                      child: Container(
                    height: MediaQuery.of(context).size.width * 0.75,
                    width: MediaQuery.of(context).size.width * 0.75,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            width: 1,
                            color: ThemeStore.isDark
                                ? Color(0XFF1E1E24)
                                : const Color(0xFFEAEAEA)),
                        color: ThemeStore.isDark
                            ? Color(0XFF131316)
                            : const Color(0xFFF6F6F6)),
                    child: Column(
                      children: [
                        Lottie.asset("assets/lottie/collegeloading.json",
                            width: MediaQuery.of(context).size.width * 0.50,
                            height: MediaQuery.of(context).size.width * 0.50,
                            repeat: false),
                        SizedBox(
                          height: 10,
                        ),
                        Text(
                          "Fetching data...",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: ThemeStore.isDark
                                ? AppColor.colorlighthighlight
                                : AppColor.colorBlack,
                          ),
                        ),
                      ],
                    ),
                  ));
                }
                return Column(
                  children: [
                    SizedBox(
                      height: 50,
                    ),
                    _buildCategoryBar(),
                    Expanded(child: _buildList()),
                  ],
                );
              }));
        });
  }

  final ScrollController _articleCategoryScrollController = ScrollController();
  final Map<String, GlobalKey> _articleCategoryKeys = {};
  String? _previousArticleCategory;

  void _scrollToSelectedArticleCategory(String categoryId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final key = _articleCategoryKeys[categoryId];
      final selectedContext = key?.currentContext;

      if (selectedContext == null) return;

      Scrollable.ensureVisible(
        selectedContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.0,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
    });
  }

  Widget _buildCategoryBar() {
    return Consumer<Collegeprovider>(
      builder: (_, p, __) {
        final selectedCategory = p.trendingNewsCategory.toString();

        // Handles both tap changes and automatic provider changes.
        if (_previousArticleCategory != selectedCategory) {
          _previousArticleCategory = selectedCategory;

          if (selectedCategory != null && selectedCategory.isNotEmpty) {
            _scrollToSelectedArticleCategory(selectedCategory);
          }
        }

        return SizedBox(
          height: 40,
          child: ListView.separated(
            controller: _articleCategoryScrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            physics: const BouncingScrollPhysics(),
            itemCount: kCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = kCategories[i];
              final categoryId = cat.category.toString();

              _articleCategoryKeys.putIfAbsent(
                categoryId,
                GlobalKey.new,
              );

              final isSelected = selectedCategory == categoryId;
              final isDark = ThemeStore.isDark;

              return Container(
                key: _articleCategoryKeys[categoryId],
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _onCategoryTap(categoryId),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        width: 1,
                        color: isSelected
                            ? Colors.transparent
                            : isDark
                                ? AppColor.colordarkborder
                                : AppColor.colorlightborder,
                      ),
                      color: isSelected
                          ? null
                          : isDark
                              ? const Color(0xFF12121A)
                              : const Color(0xFFF6F6F6),
                      gradient: isSelected
                          ? const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Color(0xFF720A84),
                                Color(0xFFCA11EA),
                              ],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      Constants.Applanguage == "English"
                          ? cat.label ?? ""
                          : cat.tamillabel ?? "",
                      style: Constants.Applanguage == "English"
                          ? GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColor.colorWhite
                                  : isDark
                                      ? const Color(0xFFB8B8C7)
                                      : const Color(0xFF595151),
                            )
                          : GoogleFonts.anekTamil(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColor.colorWhite
                                  : isDark
                                      ? const Color(0xFFB8B8C7)
                                      : const Color(0xFF595151),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

Widget _buildList() {
  return Consumer<Collegeprovider>(
    builder: (context, value, child) {
      if (value.CollegedataLoading) {
        return Center(
          child: fullScreenLoader(),
        );
      }

      if (value.collegedata == null) {
        return const Center(
          child: Text(
            "College data is not available",
          ),
        );
      }

      final collegeData = value.collegedata;

      switch (value.trendingNewsCategory) {
        case "modern_medicine":
          return DentalCollegeListPage(
            key: const ValueKey("modern_medicine"),
            collegeList: collegeData?.modern_medicine ?? [],
          );

        case "dental_physio":
          return DentalCollegeListPage(
            key: const ValueKey("dental_physio"),
            collegeList: collegeData?.dentalcollege ?? [],
          );

        case "ayush":
          return DentalCollegeListPage(
            key: const ValueKey("ayush"),
            collegeList: collegeData?.ayush ?? [],
          );

        case "mbbs":
          return MbbsCollegeListPage(
            collegeList: collegeData?.mbbs ?? [],
          );

        case "nursing":
          return DentalCollegeListPage(
            key: const ValueKey("nursing"),
            collegeList: collegeData?.nursing ?? [],
          );

        case "pharmacy":
          return PharmacyCollegeListPage(
            key: const ValueKey("pharmacy"),
            filteredCollegeList: collegeData?.pharmacy ?? [],
          );

        case "arts":
          return ArtsCollegeListPage(
            collegeList: collegeData?.arts ?? [],
          );

        case "engineering":
          return EngineeringCollegeListPage(
            collegeList: collegeData?.engineering ?? [],
          );

        default:
          return const Center(
            child: Text("No category selected"),
          );
      }
    },
  );
}

class CategoryTab {
  final String label;
  final String tamillabel;
  final IconData icon;
  final String category;
  const CategoryTab(this.label, this.tamillabel, this.icon, this.category);
}
