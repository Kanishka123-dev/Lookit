import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/models/home/Collegelistmodal.dart';

class ArtsCollegeListPage extends StatefulWidget {
  final List<ArtscollegeCollege> collegeList;

  const ArtsCollegeListPage({
    super.key,
    required this.collegeList,
  });

  @override
  State<ArtsCollegeListPage> createState() => _ArtsCollegeListPageState();
}

class _ArtsCollegeListPageState extends State<ArtsCollegeListPage> {
  final TextEditingController searchController = TextEditingController();

  List<ArtscollegeCollege> filteredCollegeList = [];

  @override
  void initState() {
    super.initState();
    filteredCollegeList = List<ArtscollegeCollege>.from(widget.collegeList);
  }

  @override
  void didUpdateWidget(covariant ArtsCollegeListPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.collegeList, widget.collegeList)) {
      searchController.clear();

      setState(() {
        filteredCollegeList = List<ArtscollegeCollege>.from(widget.collegeList);
      });
    }
  }

  void searchCollege(String value) {
    final query = value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredCollegeList = List<ArtscollegeCollege>.from(widget.collegeList);
        return;
      }

      filteredCollegeList = widget.collegeList.where((college) {
        final name = _cleanText(college.name ?? '').toLowerCase();

        final place = _cleanText(college.place ?? '').toLowerCase();

        final district = _cleanText(college.district ?? '').toLowerCase();

        final established = college.established?.toString().toLowerCase() ?? '';

        return name.contains(query) ||
            place.contains(query) ||
            district.contains(query) ||
            established.contains(query);
      }).toList();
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
        final bool isDark = ThemeStore.isDark;

        final Color backgroundColor =
            isDark ? const Color(0xFF0B0B0F) : const Color(0xFFF8F4F1);

        final Color boxColor =
            isDark ? const Color(0xFF131316) : const Color(0xFFF6F6F6);

        final Color borderColor =
            isDark ? const Color(0xFF1E1E24) : const Color(0xFFEAEAEA);

        final Color textColor =
            isDark ? const Color(0xFFDDDDDD) : const Color(0xFF1B1B1B);

        final Color secondaryTextColor =
            isDark ? Colors.white54 : Colors.black54;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
                child: TextField(
                  controller: searchController,
                  onChanged: searchCollege,
                  textInputAction: TextInputAction.search,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search college name, place or district',
                    hintStyle: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: secondaryTextColor,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: secondaryTextColor,
                    ),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: clearSearch,
                            icon: Icon(
                              Icons.close_rounded,
                              color: secondaryTextColor,
                            ),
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
                      borderSide: const BorderSide(
                        color: Color(0xFF7B2FBE),
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              _buildResultCount(isDark),
              Expanded(
                child: filteredCollegeList.isEmpty
                    ? _buildEmptyState(isDark)
                    : SlidableAutoCloseBehavior(
                        child: ListView.separated(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(
                            14,
                            8,
                            14,
                            25,
                          ),
                          itemCount: filteredCollegeList.length,
                          separatorBuilder: (_, __) {
                            return const SizedBox(height: 10);
                          },
                          itemBuilder: (context, index) {
                            final college = filteredCollegeList[index];

                            return _buildCollegeItem(
                              college: college,
                              index: index,
                              isDark: isDark,
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultCount(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 8,
      ),
      child: Row(
        children: [
          Text(
            '${filteredCollegeList.length} arts colleges found',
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
    required ArtscollegeCollege college,
    required int index,
    required bool isDark,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Slidable(
        key: ValueKey(
          '${college.name}-${college.place}-${college.established}',
        ),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.30,
          children: [
            CustomSlidableAction(
              onPressed: (_) {
                _showCollegeDetails(
                  college: college,
                  index: index,
                );
              },
              backgroundColor: const Color(0xFF720A84),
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
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              _showCollegeDetails(
                college: college,
                index: index,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF15151B) : Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF24242C)
                      : const Color(0xFFEAECEF),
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
                  _buildSerialNumberBox(index),
                  const SizedBox(width: 13),
                  Expanded(
                    child: _buildCollegeInformation(
                      college,
                      isDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildRightArrow(isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSerialNumberBox(int index) {
    return Container(
      height: 48,
      width: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF720A84),
            Color(0xFFCA11EA),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '#${index + 1}',
        textAlign: TextAlign.center,
        style: GoogleFonts.dmSans(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildCollegeInformation(
    ArtscollegeCollege college,
    bool isDark,
  ) {
    final String name = _cleanText(college.name ?? '');

    final String place = _cleanText(college.place ?? '');

    final String district = _cleanText(college.district ?? '');

    final String established = college.established?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isEmpty ? 'College name unavailable' : name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF161616),
          ),
        ),
        if (place.isNotEmpty || district.isNotEmpty) ...[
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
                  _buildLocation(place, district),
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
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            if (district.isNotEmpty)
              _buildSmallChip(
                icon: Icons.map_outlined,
                text: district,
                backgroundColor:
                    isDark ? const Color(0xFF21212A) : const Color(0xFFF1EEFA),
                textColor: isDark ? Colors.white70 : const Color(0xFF6750A4),
              ),
            if (established.isNotEmpty)
              _buildSmallChip(
                icon: Icons.calendar_month_outlined,
                text: 'Since $established',
                backgroundColor:
                    isDark ? const Color(0xFF29251B) : const Color(0xFFFFF7DF),
                textColor:
                    isDark ? const Color(0xFFFFD666) : const Color(0xFF9C6C00),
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
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: textColor,
          ),
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 135,
            ),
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
              'No arts colleges found',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try searching with another college name, place or district.',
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

  void _showCollegeDetails({
    required ArtscollegeCollege college,
    required int index,
  }) {
    final bool isDark = ThemeStore.isDark;

    final String name = _cleanText(college.name ?? '');

    final String place = _cleanText(college.place ?? '');

    final String district = _cleanText(college.district ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.78,
            ),
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              25,
            ),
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
                      _buildSerialNumberBox(index),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name.isEmpty ? 'Arts College' : name,
                              style: GoogleFonts.dmSans(
                                fontSize: 17,
                                height: 1.3,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            if (place.isNotEmpty || district.isNotEmpty) ...[
                              const SizedBox(height: 7),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 15,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black54,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      _buildLocation(
                                        place,
                                        district,
                                      ),
                                      style: GoogleFonts.dmSans(
                                        fontSize: 12,
                                        height: 1.35,
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailsRow(
                    icon: Icons.school_outlined,
                    title: 'College Name',
                    value: college.name,
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.location_city_outlined,
                    title: 'Place',
                    value: college.place,
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.map_outlined,
                    title: 'District',
                    value: college.district,
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.calendar_month_outlined,
                    title: 'Established Year',
                    value: college.established?.toString(),
                    isDark: isDark,
                  ),
                  if (college.established != null)
                    _buildDetailsRow(
                      icon: Icons.history_rounded,
                      title: 'College Age',
                      value: _calculateCollegeAge(
                        int.parse(college.established!),
                      ),
                      isDark: isDark,
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF720A84),
                                Color(0xFFCA11EA),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(
                            child: Text(
                              "Close Details",
                              style: GoogleFonts.dmSans(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
      },
    );
  }

  Widget _buildDetailsRow({
    required IconData icon,
    required String title,
    required String? value,
    required bool isDark,
  }) {
    final String cleanValue = _cleanText(value ?? '');

    if (cleanValue.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202027) : const Color(0xFFF6F7F9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  cleanValue,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    height: 1.35,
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

  String _buildLocation(
    String place,
    String district,
  ) {
    if (place.isNotEmpty && district.isNotEmpty) {
      if (place.toLowerCase() == district.toLowerCase()) {
        return district;
      }

      return '$place, $district';
    }

    if (place.isNotEmpty) {
      return place;
    }

    return district;
  }

  String _calculateCollegeAge(int establishedYear) {
    final currentYear = DateTime.now().year;
    final age = currentYear - establishedYear;

    if (age < 0) {
      return 'Invalid established year';
    }

    if (age == 0) {
      return 'Established this year';
    }

    return '$age years';
  }

  String _cleanText(String value) {
    return value.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
