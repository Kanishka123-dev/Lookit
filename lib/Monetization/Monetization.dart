import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Monetization/AmountWithdrawal.dart';
import 'package:makkalcalendar/Monetization/CashWithdrawal.dart';
import 'package:makkalcalendar/Monetization/ComingSoonPage.dart';
import 'package:makkalcalendar/Monetization/ContentBoost.dart';
import 'package:makkalcalendar/Monetization/LookitPremium.dart'
    hide CashWithdrawalPage;
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/Monetization/WithdrawalPage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';

class _RedeemOption {
  final String emoji;
  final String title;
  final VoidCallback onTap;

  const _RedeemOption({
    required this.emoji,
    required this.title,
    required this.onTap,
  });
}

class MonetizationDashboard extends StatefulWidget {
  const MonetizationDashboard({super.key});

  @override
  State<MonetizationDashboard> createState() => _MonetizationDashboardState();
}

class _MonetizationDashboardState extends State<MonetizationDashboard> {
  static const Color _creditsPurple = Color(0xFF9A2CAF);
  static const Color _activeGreen = Color(0xFF35D04A);
  static const Color _headingPlum = Color(0xFF5B1568);

  int _credits = 0;
  bool _isLoadingCredits = true;

  int get reservedCredits => 1000;

  int get availableCredits =>
      (_credits - reservedCredits).clamp(0, _credits).toInt();

  @override
  void initState() {
    super.initState();
    _fetchCreatorSummary();
  }

  Future<void> _fetchCreatorSummary() async {
    try {
      final result = await APIServices().getCreatorSummary();

      final summary = result?['data'];

      int totalCredits = 0;

      if (summary is Map) {
        totalCredits = int.tryParse('${summary['total_points'] ?? 0}') ?? 0;
      } else if (result is Map) {
        totalCredits = int.tryParse('${result['total_points'] ?? 0}') ?? 0;
      }

      if (!mounted) return;

      setState(() {
        _credits = totalCredits;
        _isLoadingCredits = false;
      });
    } catch (e) {
      debugPrint('Creator Summary Error: $e');

      if (!mounted) return;

      setState(() {
        _isLoadingCredits = false;
      });
    }
  }

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  List<_RedeemOption> get _options => [
    _RedeemOption(
      emoji: '💰',
      title: 'Cash withdrawal',
      onTap: () {
        // navigatePush(
        //   context,
        //   WithdrawalPage(
        //     availableCredits: availableCredits,
        //     reservedCredits: reservedCredits,
        //   ),
        // );
        // navigatePush(context, LookitCreditsCheckout(availableCredits:availableCredits,));
        navigatePush(context, ComingSoonPage(featureName: 'Cash Withdrawal'));
      },
    ),
    _RedeemOption(
      emoji: '⭐',
      title: 'Lookit premium',
      onTap: () {
        navigatePush(context, LookitPremiumPage());
      },
    ),
    _RedeemOption(
      emoji: '🚀',
      title: 'Content Boost',
      onTap: () {
        navigatePush(context, ContentBoostPage());
      },
    ),
    _RedeemOption(
      emoji: ' 🎟️',
      title: 'Event Pass',
      onTap: () {
        navigatePush(context, ComingSoonPage(featureName: 'Event Pass'));
      },
    ),
    _RedeemOption(
      emoji: '🎁',
      title: 'Coupons & Gifts',
      onTap: () {
        navigatePush(context, ComingSoonPage(featureName: 'Coupons & Gifts'));
      },
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 18),
                  _buildMonetizationCard(),
                  const SizedBox(height: 16),
                  Text(
                    "Explore your earning options",
                    style: GoogleFonts.dmSans(
                      color: _headingPlum,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildRedeemOptionsCard(),
                  const SizedBox(height: 100),
                  Center(
                    child: Text(
                      "Lookit monetization policy 0.1",
                      style: GoogleFonts.dmSans(
                        color: Colors.black45,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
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
    );
  }

  Widget _buildMonetizationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: _activeGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                "MONETIZATION ACTIVE",
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            "Ways to use your earnings",
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Use your Lookit credits for rewards, premium features, boosts, and more",
            style: GoogleFonts.dmSans(
              color: const Color(0xFFD6BFD9),
              fontSize: 11,
              fontWeight: FontWeight.normal,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: _creditsPurple,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "Lookit credits",
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  _isLoadingCredits ? 'Loading...' : _formatNumber(_credits),
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRedeemOptionsCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFD6C3DE),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: List.generate(_options.length, (index) {
          final option = _options[index];
          final isLast = index == _options.length - 1;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? const Radius.circular(22) : Radius.zero,
                    bottom: isLast ? const Radius.circular(22) : Radius.zero,
                  ),
                  onTap: option.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        // Emoji badge
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                            color: Color(0xFFEDE0D0),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            option.emoji,
                            style: const TextStyle(fontSize: 19),
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Title
                        Expanded(
                          child: Text(
                            option.title,
                            style: GoogleFonts.dmSans(
                              color: Colors.black87,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Arrow
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFF5B1568),
                          size: 27,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFC3A9CE),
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
