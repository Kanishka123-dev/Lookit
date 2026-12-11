import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One selectable plan in the "Choose a plan" list.
class _PlanOption {
  final String label;
  final int credits;

  const _PlanOption({required this.label, required this.credits});
}

class LookitPremiumPage extends StatefulWidget {
  const LookitPremiumPage({super.key});

  @override
  State<LookitPremiumPage> createState() => _LookitPremiumPageState();
}

class _LookitPremiumPageState extends State<LookitPremiumPage> {
  static const Color _headingPlum = Color(0xFF5B1568);
  static const Color _cardLavender = Color(0xFFD6C3DE);
  static const Color _dividerLavender = Color(0xFFC3A9CE);
  static const Color _deepPlum = Color(0xFF3A0442);

  static const LinearGradient _purpleGradient = LinearGradient(
    colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );

  int _credits = 0;
  bool _isLoadingCredits = true;

  final List<_PlanOption> _plans = const [
    _PlanOption(label: '1 month', credits: 2000),
    _PlanOption(label: '3 month', credits: 4500),
    _PlanOption(label: '6 month', credits: 7500),
  ];

  int _selectedPlan = 0;

  final List<String> _included = const [
    'Ad-free browsing',
    'Priority reach on your content',
    'Early access to new features',
    'Priority support',
  ];

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  void _showPremiumSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 65,
                  width: 65,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F7EC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF2EBD4E),
                    size: 42,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Premium Activated!',
                  style: GoogleFonts.dmSans(
                    color: _headingPlum,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your Lookit Premium has been activated successfully.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _headingPlum,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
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

  @override
  void initState() {
    super.initState();
    fetchCreatorCredits();
  }

  Future<void> fetchCreatorCredits() async {
    try {
      final result = await APIServices().getCreatorSummary();

      // Your API returns total_points inside result['data'].
      final summary = result is Map
          ? (result['data'] is Map ? result['data'] : result)
          : null;

      final credits = int.tryParse('${summary?['total_points'] ?? 0}') ?? 0;

      if (!mounted) return;

      setState(() {
        _credits = credits;
      });
    } catch (e) {
      debugPrint('Failed to fetch Lookit credits: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCredits = false;
        });
      }
    }
  }

  bool _isRedeeming = false;

  Widget build(BuildContext context) {
    final selected = _plans[_selectedPlan];
    final canRedeem = selected.credits <= _credits;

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

                  _buildGoPremiumCard(),

                  const SizedBox(height: 16),

                  Text(
                    'Choose a plan',
                    style: GoogleFonts.dmSans(
                      color: _headingPlum,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _buildPlansCard(),

                  const SizedBox(height: 16),

                  _buildIncludedCard(),

                  const SizedBox(height: 16),

                  _buildRedeemButton(selected, canRedeem),

                  const SizedBox(height: 10),

                  Center(
                    child: Text(
                      canRedeem
                          ? 'You have ${_formatNumber(_credits)} credits available'
                          : 'You need ${_formatNumber(selected.credits - _credits)} more credits',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        color: Colors.black45,
                        fontSize: 11.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),

                  Center(
                    child: Text(
                      'Lookit monetization policy 0.1',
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
      ),
    );
  }

  // Header matches MonetizationDashboard.
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: const Icon(Icons.arrow_back, size: 20),
        ),
        const SizedBox(width: 5),
        Text(
          'Lookit Premium',
          style: GoogleFonts.dmSans(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Main purple card uses the dashboard gradient and dimensions.
  Widget _buildGoPremiumCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
      decoration: BoxDecoration(
        gradient: _purpleGradient,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.star_border_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Go premium',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Unlock ad-free browsing, priority reach, and early access to new features.',
            style: GoogleFonts.dmSans(
              color: const Color(0xFFD6BFD9),
              fontSize: 11,
              fontWeight: FontWeight.normal,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 12),

          // Credits display styled like the dashboard credits container.
          Container(
            width: double.infinity,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF9A2CAF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lookit credits',
                  style: GoogleFonts.dmSans(color: Colors.white, fontSize: 13),
                ),
                Text(
                  _isLoadingCredits
                      ? 'Loading credits...'
                      : _formatNumber(_credits),
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // All plans appear inside one lavender container,
  // matching the dashboard's redeem options list.
  Widget _buildPlansCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardLavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: List.generate(_plans.length, (index) {
          final plan = _plans[index];
          final isSelected = _selectedPlan == index;
          final isLast = index == _plans.length - 1;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? const Radius.circular(22) : Radius.zero,
                    bottom: isLast ? const Radius.circular(22) : Radius.zero,
                  ),
                  onTap: () {
                    setState(() {
                      _selectedPlan = index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? _headingPlum
                                : Colors.transparent,
                            border: Border.all(color: _headingPlum, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 15,
                                )
                              : null,
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Text(
                            plan.label,
                            style: GoogleFonts.dmSans(
                              color: Colors.black87,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Text(
                          '${_formatNumber(plan.credits)} credits',
                          style: GoogleFonts.dmSans(
                            color: _headingPlum,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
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

  // Included benefits use the same lavender card and rounded corners.
  Widget _buildIncludedCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardLavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "What's included",
            style: GoogleFonts.dmSans(
              color: _headingPlum,
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          for (final item in _included)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: _headingPlum,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.dmSans(
                        color: Colors.black87,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRedeemButton(_PlanOption selected, bool canRedeem) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _purpleGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: (_isLoadingCredits || _isRedeeming)
              ? null
              : () async {
                  if (!canRedeem) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'You need ${_formatNumber(selected.credits - _credits)} '
                          'more credits.',
                        ),
                        backgroundColor: _deepPlum,
                      ),
                    );
                    return;
                  }

                  // The API expects the number of months, not credits.
                  final month = switch (_selectedPlan) {
                    0 => 1,
                    1 => 3,
                    2 => 6,
                    _ => 1,
                  };

                  setState(() => _isRedeeming = true);

                  try {
                    final prefs = await SharedPreferences.getInstance();
                    final token = prefs.getString('pref_token');

                    if (token == null || token.isEmpty) {
                      throw Exception('Please log in again.');
                    }

                    final result = await APIServices().storeCreditsPremium(
                      token: token,
                      month: month,
                    );

                    if (!mounted) return;

                    // ScaffoldMessenger.of(context).showSnackBar(
                    //   SnackBar(
                    //     content: Text(
                    //       result['message']?.toString() ??
                    //           'Premium request completed.',
                    //     ),
                    //     backgroundColor: _deepPlum,
                    //   ),
                    // );
                    // Refresh the displayed credits after a successful response.

                    if (result['success'] == true) {
                      await fetchCreatorCredits();

                      if (!mounted) return;
                      final premiumResult = await APIServices()
                          .getPremiumStatus();

                      debugPrint('PREMIUM RESULT: $premiumResult');

                      _showPremiumSuccessDialog();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            result['message']?.toString() ??
                                'Unable to activate Premium.',
                          ),
                          backgroundColor: Colors.red.shade700,
                        ),
                      );
                    }
                    await fetchCreatorCredits();
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          e.toString().replaceFirst('Exception: ', ''),
                        ),
                        backgroundColor: Colors.red.shade700,
                      ),
                    );
                  } finally {
                    if (mounted) {
                      setState(() => _isRedeeming = false);
                    }
                  }
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: Text(
            _isRedeeming
                ? 'Processing...'
                : 'Redeem ${selected.label} - '
                      '${_formatNumber(selected.credits)} credits',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
