import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/models/home/Collegelistmodal.dart';

class EngineeringCollegeListPage extends StatefulWidget {
  final List<EngineeringCollege> collegeList;

  const EngineeringCollegeListPage({
    super.key,
    required this.collegeList,
  });

  @override
  State<EngineeringCollegeListPage> createState() =>
      _EngineeringCollegeListPageState();
}

class _EngineeringCollegeListPageState
    extends State<EngineeringCollegeListPage> {
  final TextEditingController searchController = TextEditingController();

  List<EngineeringCollege> filteredCollegeList = [];

  @override
  void initState() {
    super.initState();

    filteredCollegeList = List<EngineeringCollege>.from(
      widget.collegeList,
    );
  }

  @override
  void didUpdateWidget(
    covariant EngineeringCollegeListPage oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.collegeList, widget.collegeList)) {
      searchController.clear();

      setState(() {
        filteredCollegeList = List<EngineeringCollege>.from(
          widget.collegeList,
        );
      });
    }
  }

  void searchCollege(String value) {
    final query = value.trim().toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredCollegeList = List<EngineeringCollege>.from(
          widget.collegeList,
        );
        return;
      }

      filteredCollegeList = widget.collegeList.where((college) {
        final collegeName = _cleanText(
          college.collegeName ?? '',
        ).toLowerCase();

        final address = _cleanText(
          college.address ?? '',
        ).toLowerCase();

        final collegeCode = _cleanText(
          college.tncaCode ?? '',
        ).toLowerCase();

        final serialNumber = college.sno?.toString() ?? '';

        final pageNumber = college.pageNo?.toString() ?? '';

        return collegeName.contains(query) ||
            address.contains(query) ||
            collegeCode.contains(query) ||
            serialNumber.contains(query) ||
            pageNumber.contains(query);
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
                padding: const EdgeInsets.fromLTRB(
                  14,
                  8,
                  14,
                  6,
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: searchCollege,
                  textInputAction: TextInputAction.search,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    color: textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search college name, address or code',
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
            '${filteredCollegeList.length} engineering colleges found',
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
    required EngineeringCollege college,
    required bool isDark,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Slidable(
        key: ValueKey(
          '${college.sno}-${college.tncaCode}-${college.collegeName}',
        ),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.30,
          children: [
            CustomSlidableAction(
              onPressed: (_) {
                _showCollegeDetails(college);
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
              _showCollegeDetails(college);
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
                  _buildSerialNumberBox(college),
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

  Widget _buildSerialNumberBox(
    EngineeringCollege college,
  ) {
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
        '#${college.sno ?? '--'}',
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
    EngineeringCollege college,
    bool isDark,
  ) {
    final String collegeName = _cleanText(
      college.collegeName ?? '',
    );

    final String address = _cleanText(
      college.address ?? '',
    );

    final String collegeCode = _cleanText(
      college.tncaCode ?? '',
    );

    final String pageNumber = college.pageNo?.toString() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          collegeName.isEmpty ? 'College name unavailable' : collegeName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.dmSans(
            fontSize: 14,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : const Color(0xFF161616),
          ),
        ),
        if (address.isNotEmpty) ...[
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 15,
                color: isDark ? Colors.white54 : Colors.black45,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 11.5,
                    height: 1.35,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (collegeCode.isNotEmpty || pageNumber.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              if (collegeCode.isNotEmpty)
                _buildSmallChip(
                  icon: Icons.tag_rounded,
                  text: 'TNEA $collegeCode',
                  backgroundColor: isDark
                      ? const Color(0xFF21212A)
                      : const Color(0xFFF1EEFA),
                  textColor: isDark ? Colors.white70 : const Color(0xFF6750A4),
                ),
              if (pageNumber.isNotEmpty)
                _buildSmallChip(
                  icon: Icons.menu_book_outlined,
                  text: 'Page $pageNumber',
                  backgroundColor: isDark
                      ? const Color(0xFF29251B)
                      : const Color(0xFFFFF7DF),
                  textColor: isDark
                      ? const Color(0xFFFFD666)
                      : const Color(0xFF9C6C00),
                ),
            ],
          ),
        ],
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
              'No engineering colleges found',
              style: GoogleFonts.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Try searching with another college name, address or TNEA code.',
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

  void _showCollegeDetails(
    EngineeringCollege college,
  ) {
    final bool isDark = ThemeStore.isDark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) {
        final String collegeName = _cleanText(
          college.collegeName ?? '',
        );

        final String address = _cleanText(
          college.address ?? '',
        );

        return SafeArea(
          top: false,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.80,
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
                      _buildSerialNumberBox(college),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              collegeName.isEmpty
                                  ? 'Engineering College'
                                  : collegeName,
                              style: GoogleFonts.dmSans(
                                fontSize: 17,
                                height: 1.3,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            if (address.isNotEmpty) ...[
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
                                      address,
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
                    icon: Icons.numbers_rounded,
                    title: 'Serial Number',
                    value: college.sno?.toString(),
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.tag_rounded,
                    title: 'TNEA College Code',
                    value: college.tncaCode,
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.engineering_outlined,
                    title: 'College Name',
                    value: college.collegeName,
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.location_on_outlined,
                    title: 'College Address',
                    value: college.address,
                    isDark: isDark,
                  ),
                  _buildDetailsRow(
                    icon: Icons.menu_book_outlined,
                    title: 'Counselling Book Page',
                    value: college.pageNo == null
                        ? null
                        : 'Page ${college.pageNo}',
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

  String _cleanText(String value) {
    return value.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
