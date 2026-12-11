import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Monetization/Monetization.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EligibilityItem {
  final IconData icon;
  final String title;
  final bool completed;
  const _EligibilityItem({
    required this.icon,
    required this.title,
    required this.completed,
  });
}

class EligibleDashboard extends StatefulWidget {
  const EligibleDashboard({super.key});

  @override
  State<EligibleDashboard> createState() => _EligibleDashboardState();
}

class _EligibleDashboardState extends State<EligibleDashboard> {
  // Header palette

  // Eligibility card palette
  static const Color _cardLavender = Color(0xFFD6C3DE);
  static const Color _dividerLavender = Color(0xFFC3A9CE);
  static const Color _iconBadgeBg = Color(0xFFEDE0D0);
  static const Color _iconBadgeFg = Color(0xFF6B4226);
  static const Color _headingPlum = Color(0xFF5B1568);
  static const Color _doneGreen = Color(0xFF1F7A4A);

  int _credits = 0;
  int _creditGoal = 10000;
  bool isLoading = true;

  final List<_EligibilityItem> _items = const [
    _EligibilityItem(
      icon: Icons.how_to_reg_outlined,
      title: "Account age",
      completed: true,
    ),
    _EligibilityItem(
      icon: Icons.account_circle_outlined,
      title: "Creator profile",
      completed: true,
    ),
    _EligibilityItem(
      icon: Icons.format_list_bulleted_rounded,
      title: "Content Milestone",
      completed: true,
    ),
    _EligibilityItem(
      icon: Icons.stars_rounded,
      title: "Lookit credits",
      completed: true,
    ),
    _EligibilityItem(
      icon: Icons.indeterminate_check_box_outlined,
      title: "Account Standing",
      completed: true,
    ),
    // _EligibilityItem(
    //   icon: Icons.star_border_rounded,
    //   title: "Payout verification pending",
    //   completed: false,
    // ),
  ];

  /// 2240 -> "2,240" (no intl dependency needed).
  String _formatNumber(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => ',',
  );

  @override
  void initState() {
    super.initState();
    fetchCreatorSummary();
  }

  Future<void> fetchCreatorSummary() async {
    try {
      final result = await APIServices().getCreatorSummary();

      if (!mounted) return;

      debugPrint("Creator Summary Response: $result");

      // Get the data inside the API response
      final summary = result?['data'];

      setState(() {
        if (summary is Map) {
          _credits = int.tryParse('${summary['total_points'] ?? 0}') ?? 0;
        } else if (result is Map) {
          // Fallback if the API already returns the data directly
          _credits = int.tryParse('${result['total_points'] ?? 0}') ?? 0;
        }

        isLoading = false;
      });

      debugPrint("Lookit Credits: $_credits");
    } catch (e) {
      debugPrint("Creator Summary Error: $e");

      if (!mounted) return;

      setState(() {
        _credits = 0;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back + Monetization OUTSIDE container
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.arrow_back, size: 20),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Monetization",
                      style: GoogleFonts.dmSans(
                        color: Colors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // FIRST CONTAINER
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Monetization unlocked
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE6C15C),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "MONETIZATION UNLOCKED",
                              style: GoogleFonts.dmSans(
                                color: const Color(0xFFE6C15C),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        Text(
                          "You've reached $_creditGoal Lookit Credits",
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 3),

                        Text(
                          "you're eligible to activate monetization on your account",
                          style: GoogleFonts.dmSans(
                            color: const Color(0xFFE3D3EA),
                            fontSize: 9.5,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Credits container
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(45, 255, 255, 255),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: const Color.fromARGB(90, 255, 255, 255),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Lookit credits",
                                    style: GoogleFonts.dmSans(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFC9A55B),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFE6C15C),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "verification required",
                                          style: GoogleFonts.dmSans(
                                            color: const Color(0xFF3A0442),
                                            fontSize: 8.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isLoading
                                    ? 'Loading credits...'
                                    : _formatNumber(_credits),
                                style: GoogleFonts.dmSans(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 5),
                              SizedBox(
                                width: double.infinity,
                                height: 29,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final prefs =
                                        await SharedPreferences.getInstance();

                                    // Save that the user has reached Monetization Dashboard.
                                    await prefs.setBool(
                                      'monetization_activated',
                                      true,
                                    );

                                    if (!context.mounted) return;

                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => MonetizationDashboard(),
                                      ),
                                      (route) => route.isFirst,
                                    );
                                  }, 
                                  style: ElevatedButton.styleFrom(
                                    // backgroundColor: const Color.fromARGB(
                                    //   255,
                                    //   144,
                                    //   27,
                                    //   162,
                                    // ), // light
                                    // purple
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    padding: EdgeInsets.zero,
                                    shape: StadiumBorder(
                                      side: const BorderSide(
                                        // color: Color.fromARGB(
                                        //   255,
                                        //   135,
                                        //   41,
                                        //   152,
                                        // ), // dark purple border
                                        color: Colors.green,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    "Activate Monetization",
                                    style: GoogleFonts.dmSans(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Eligibility heading
                Text(
                  "ELIGIBILITY",
                  style: GoogleFonts.dmSans(
                    color: _headingPlum,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),

                const SizedBox(height: 10),

                _EligibilityCard(),

                const SizedBox(height: 55),

                Center(
                  child: Text(
                    "Lookit monetization policy 0.1",
                    style: GoogleFonts.dmSans(
                      color: Colors.black45,
                      fontSize: 11,
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _EligibilityCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardLavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isLast = index == _items.length - 1;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _iconBadgeBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(item.icon, color: _iconBadgeFg, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item.title,
                        style: GoogleFonts.dmSans(
                          color: Colors.black87,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Same icon in both states; green = done, gray = pending.
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: item.completed ? _doneGreen : Colors.black45,
                      size: 28,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: _dividerLavender,
                  indent: 16,
                  endIndent: 16,
                ),
            ],
          );
        }),
      ),
    );
  }
}
