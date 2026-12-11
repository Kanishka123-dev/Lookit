import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Monetization/eligible.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/Monetization/Monetization.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RequirementItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool completed;
  const _RequirementItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.completed,
  });
}

class EarningsDashboard extends StatefulWidget {
  const EarningsDashboard({super.key});

  @override
  State<EarningsDashboard> createState() => _EarningsDashboardState();
}

class _EarningsDashboardState extends State<EarningsDashboard> {
  static const Color _cardLavender = Color(0xFFD6C3DE);
  static const Color _dividerLavender = Color(0xFFC3A9CE);
  static const Color _bannerLavender = Color(0xFFCDB4D6);
  static const Color _iconBadgeBg = Color(0xFFEDE0D0);
  static const Color _iconBadgeFg = Color(0xFF6B4226);
  static const Color _headingPlum = Color(0xFF5B1568);

  Map<String, dynamic>? creatorSummary;
  bool isLoading = true;

  bool get allRequirementsCompleted {
    if (creatorSummary == null) return false;

    return creatorSummary!['approved_age'] == 'yes' &&
        creatorSummary!['channel_approved'] == 'yes' &&
        creatorSummary!['post_eligible'] == 'yes' &&
        creatorSummary!['points_eligible'] == 'yes' &&
        creatorSummary!['account_standing'] == 'yes';
  }

  List<_RequirementItem> get requirements {
    return [
      _RequirementItem(
        icon: Icons.person_outline_rounded,
        title: "Account age",
        subtitle: "${creatorSummary?['approved_days'] ?? 0}/90 days active",
        completed: creatorSummary?['approved_age'] == 'yes',
      ),
      _RequirementItem(
        icon: Icons.account_circle_outlined,
        title: "Creator profile",
        subtitle: "Profile completed",
        completed: creatorSummary?['channel_approved'] == 'yes',
      ),
      _RequirementItem(
        icon: Icons.format_list_bulleted_rounded,
        title: "Content Milestone",
        subtitle:
            "${creatorSummary?['total_content'] ?? 0}/100 eligible content",
        completed: creatorSummary?['post_eligible'] == 'yes',
      ),
      _RequirementItem(
        icon: Icons.stars_rounded,
        title: "Lookit credits",
        subtitle: "${creatorSummary?['total_points'] ?? 0}/10,000 credits",
        completed: creatorSummary?['points_eligible'] == 'yes',
      ),
      _RequirementItem(
        icon: Icons.crop_square_rounded,
        title: "Account Standing",
        subtitle: "Good Standing, No violation",
        completed: creatorSummary?['account_standing'] == 'yes',
      ),
    ];
  }

  Future<void> openMonetization(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();

    final isActivated = prefs.getBool('monetization_activated') ?? false;

    if (!context.mounted) return;

    if (isActivated) {
      navigatePush(context, MonetizationDashboard());
    } else {
      navigatePush(context, const EarningsDashboard());
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCreatorSummary();
  }

  Future<void> fetchCreatorSummary() async {
    try {
      final result = await APIServices().getCreatorSummary();

      if (!mounted) return;

      print("UI Creator Summary: $result");

      final summary = result['data'];

      setState(() {
        creatorSummary = summary is Map
            ? Map<String, dynamic>.from(summary)
            : null;

        isLoading = false;
      });
    } catch (e) {
      debugPrint("UI Creator Summary Error: $e");

      if (!mounted) return;

      setState(() {
        creatorSummary = null;
        isLoading = false;
      });
    }
  }

  Widget build(BuildContext context) {
    final int totalPoints =
        int.tryParse('${creatorSummary?['total_points'] ?? 0}') ?? 0;

    const int creditGoal = 10000;

    final double creditProgress = (totalPoints / creditGoal).clamp(0.0, 1.0);
    final Color primaryText = Colors.black;

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    const Icon(Icons.arrow_back),
                    const SizedBox(width: 5),
                    Text(
                      "Monetization",
                      style: GoogleFonts.dmSans(
                        color: primaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                Container(
                  width: double.infinity,
                  height: 270,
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.lock_rounded, color: Colors.white),
                        const SizedBox(height: 5),
                        Text(
                          "Lookit Monetization",
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "MONETIZATION LOCKED",
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "Complete all requirements below to activate monetization",
                          style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                        SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 144, 53, 160),
                                Color(0xFF720A84),
                              ],
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color.fromARGB(129, 255, 255, 255),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "Lookit Credicts",
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "$totalPoints / 10,000",
                                      style: GoogleFonts.dmSans(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(
                                    value: creditProgress,
                                    minHeight: 10,
                                    backgroundColor: Colors.white24,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  totalPoints >= creditGoal
                                      ? "Credit requirement completed"
                                      : "${creditGoal - totalPoints} credits away from eligibility",
                                  style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  "REQUIREMENTS",
                  style: GoogleFonts.dmSans(
                    color: _headingPlum,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.6,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _cardLavender,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: List.generate(requirements.length, (index) {
                      final item = requirements[index];
                      final isLast = index == requirements.length - 1;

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
                                  child: Icon(
                                    item.icon,
                                    color: _iconBadgeFg,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: GoogleFonts.dmSans(
                                          color: Colors.black87,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.subtitle,
                                        style: GoogleFonts.dmSans(
                                          color: Colors.black54,
                                          fontSize: 12,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Icon(
                                  item.completed
                                      ? Icons.check_circle_rounded
                                      : Icons.check_circle_outline_rounded,
                                  color: item.completed
                                      ? const Color(0xFF2E9E4F)
                                      : Colors.black38,
                                  size: 26,
                                ),
                              ],
                            ),
                          ),
                          if (!isLast)
                            Divider(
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
                ),

                const SizedBox(height: 14),

                // Monetization locked info banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _bannerLavender,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lock_rounded,
                        color: Colors.black87,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Monetization locked",
                              style: GoogleFonts.dmSans(
                                color: Colors.black87,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (creatorSummary?['total_points'] ?? 0) >= 10000
                                  ? "You have reached the required credits."
                                  : "Earn ${10000 - (creatorSummary?['total_points'] ?? 0)} more credits to unlock. "
                                        "Keep creating quality content to reach your goal faster",
                              style: GoogleFonts.dmSans(
                                color: Colors.black54,
                                fontSize: 11.5,
                                fontWeight: FontWeight.normal,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Activate button — disabled-looking since requirements
                // aren't all met yet; wire this to your real eligibility
                // check before enabling the tap action.
                SizedBox(
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ElevatedButton(
                      onPressed: allRequirementsCompleted
                          ? () {
                              navigatePush(context, const EligibleDashboard());
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: allRequirementsCompleted
                            ? Colors.transparent
                            : Colors.grey.shade400,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            allRequirementsCompleted
                                ? Icons.check_circle_rounded
                                : Icons.lock_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "ACTIVATE MONETIZATION",
                            style: GoogleFonts.dmSans(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Center(
                  child: Text(
                    "Lookit monetization policy 0.1",
                    style: GoogleFonts.dmSans(
                      color: Colors.black45,
                      fontSize: 11,
                      fontWeight: FontWeight.normal,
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
}
