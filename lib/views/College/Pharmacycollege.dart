import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/models/home/Collegelistmodal.dart';

class PharmacyCollegeListPage extends StatefulWidget {
  List<PharmacyCollege> filteredCollegeList;

  PharmacyCollegeListPage({super.key, required this.filteredCollegeList});

  @override
  State<PharmacyCollegeListPage> createState() =>
      _PharmacyCollegeListPageState();
}

class _PharmacyCollegeListPageState extends State<PharmacyCollegeListPage> {
  final TextEditingController searchController = TextEditingController();

  List<PharmacyCollege> filteredCollegeList = [];

  @override
  void initState() {
    super.initState();
    filteredCollegeList = widget.filteredCollegeList;
  }

  void searchCollege(String value) {
    final query = value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredCollegeList = widget.filteredCollegeList;
      } else {
        filteredCollegeList = widget.filteredCollegeList.where((college) {
          final collegeName = college.college!.toLowerCase();
          final district = college.district!.toLowerCase();
          final stream = college.stream!.toLowerCase();

          return collegeName.contains(query) ||
              district.contains(query) ||
              stream.contains(query);
        }).toList();
      }
    });
  }

  void clearSearch() {
    searchController.clear();
    searchCollege('');
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return Scaffold(
            backgroundColor: bgColor,
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                  child: TextField(
                    controller: searchController,
                    onChanged: searchCollege,
                    textInputAction: TextInputAction.search,
                    style: GoogleFonts.dmSans(fontSize: 14, color: TextColor),
                    decoration: InputDecoration(
                      hintText: 'Search college name or district',
                      hintStyle: GoogleFonts.dmSans(
                          fontSize: 13, color: highlihtColor),
                      prefixIcon:
                          Icon(Icons.search_rounded, color: highlihtColor),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: clearSearch,
                              color: highlihtColor,
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      filled: true,
                      fillColor: boxColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: borderColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              BorderSide(color: Color(0xFF7B2FBE), width: 1.4)),
                    ),
                  ),
                ),
                _buildResultCount(isDark),
                Expanded(
                  child: filteredCollegeList.isEmpty
                      ? _buildEmptyState(isDark)
                      : SlidableAutoCloseBehavior(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(14, 8, 14, 25),
                            itemCount: filteredCollegeList.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final college = filteredCollegeList[index];

                              return _buildCollegeItem(
                                college: college,
                                isDark: isDark,
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          );
        });
  }

  Widget _buildResultCount(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
      child: Row(
        children: [
          Text(
            '${filteredCollegeList.length} colleges found',
            style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.swipe_left_rounded,
            size: 17,
            color: isDark ? Colors.white54 : Colors.black45,
          ),
          const SizedBox(width: 5),
          Text(
            'Swipe for details',
            style: GoogleFonts.dmSans(
              fontSize: 11,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollegeItem({
    required PharmacyCollege college,
    required bool isDark,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Slidable(
        key: ValueKey('${college.rank}-${college.college}'),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.30,
          children: [
            CustomSlidableAction(
              onPressed: (_) {
                _showCollegeDetails(college);
              },
              backgroundColor: const Color(0xFF6750A4),
              foregroundColor: Colors.white,
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.visibility_outlined,
                    size: 24,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'View\nDetails',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => _showCollegeDetails(college),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF15151B) : Colors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(
                color:
                    isDark ? const Color(0xFF24242C) : const Color(0xFFEAECEF),
              ),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.035),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildRankBox(college, isDark),
                const SizedBox(width: 13),
                Expanded(
                  child: _buildCollegeInformation(college, isDark),
                ),
                const SizedBox(width: 8),
                _buildRightArrow(isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRankBox(
    PharmacyCollege college,
    bool isDark,
  ) {
    return Container(
      height: 48,
      width: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6750A4),
            Color(0xFF8B6BCB),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        college.rank ?? "",
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildCollegeInformation(
    PharmacyCollege college,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _cleanText(college.college ?? ""),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF161616),
          ),
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 15,
              color: isDark ? Colors.white54 : Colors.black45,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                _cleanText(college.district ?? ""),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmSans(
                  fontSize: 11.5,
                  color: isDark ? Colors.white60 : Colors.black54,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _buildSmallChip(
              icon: Icons.school_outlined,
              text: college.stream ?? "",
              backgroundColor:
                  isDark ? const Color(0xFF21212A) : const Color(0xFFF1EEFA),
              textColor: isDark ? Colors.white70 : const Color(0xFF6750A4),
            ),
            _buildSmallChip(
              icon: Icons.star_rounded,
              text: college.rating ?? "",
              backgroundColor:
                  isDark ? const Color(0xFF29251B) : const Color(0xFFFFF7DF),
              textColor:
                  isDark ? const Color(0xFFFFD666) : const Color(0xFF9C6C00),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              'Fees',
              style: GoogleFonts.dmSans(
                fontSize: 11,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              college.fees ?? "",
              style: GoogleFonts.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color:
                    isDark ? const Color(0xFF8ED7B4) : const Color(0xFF087B45),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmallChip({
    required IconData icon,
    required String text,
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: textColor),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 130),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightArrow(bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Container(
        height: 30,
        width: 25,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF202027) : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          Icons.chevron_left_rounded,
          size: 18,
          color: isDark ? Colors.white54 : Colors.black45,
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 75,
              width: 75,
              decoration: BoxDecoration(
                color:
                    isDark ? const Color(0xFF191920) : const Color(0xFFEDEAF6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 35,
                color: Color(0xFF6750A4),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No colleges found',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try searching with another college name or district.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                fontSize: 12,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCollegeDetails(PharmacyCollege college) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF15151B) : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  height: 5,
                  width: 45,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.black12,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRankBox(college, isDark),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _cleanText(college.college ?? ""),
                            style: GoogleFonts.dmSans(
                              fontSize: 17,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _cleanText(college.district ?? ""),
                            style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: isDark ? Colors.white54 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildDetailsRow(
                  icon: Icons.school_outlined,
                  title: 'Course / Stream',
                  value: college.stream ?? "",
                  isDark: isDark,
                ),
                _buildDetailsRow(
                  icon: Icons.currency_rupee_rounded,
                  title: 'College Fees',
                  value: college.fees ?? "",
                  isDark: isDark,
                ),
                _buildDetailsRow(
                  icon: Icons.star_outline_rounded,
                  title: 'Student Rating',
                  value: college.rating ?? "",
                  isDark: isDark,
                ),
                _buildDetailsRow(
                  icon: Icons.workspace_premium_outlined,
                  title: 'India Ranking',
                  value: college.ranking ?? "",
                  isDark: isDark,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(bottomSheetContext);
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: const Color(0xFF6750A4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Close Details',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailsRow({
    required IconData icon,
    required String title,
    required String value,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202027) : const Color(0xFFF6F7F9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF6750A4).withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: const Color(0xFF6750A4),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _cleanText(value),
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _cleanText(String value) {
    return value.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
