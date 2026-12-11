import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

/// A shared "Coming soon" placeholder shown instead of an empty page
/// for features whose UI/API isn't ready yet (Event Passes, Coupons,
/// Gift Cards, etc.).
///
/// Usage:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(
///     builder: (_) => const ComingSoonPage(
///       featureName: 'Gift Cards',
///     ),
///   ),
/// );
/// ```
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({
    super.key,
    required this.featureName,
    this.message,
    this.lottieUrl = _defaultLottieUrl,
  });

  /// e.g. "Event Passes", "Coupons", "Gift Cards"
  final String featureName;

  /// Optional override for the body copy. Defaults to a generic
  /// "we'll update you soon" message that references [featureName].
  final String? message;

  /// The Lottie animation shown above the text. Pass a different URL
  /// per page call (see usage examples at the bottom of this file) to
  /// give Event Passes / Coupons / Gift Cards their own animation —
  /// ↓↓↓ THIS is the one line you change per page ↓↓↓
  final String lottieUrl;

  // Generic "coming soon" themed animation used when no lottieUrl is
  // passed in. Swap this single constant if you just want one shared
  // animation across every "coming soon" page.
  static const String _defaultLottieUrl =
      'https://assets9.lottiefiles.com/packages/lf20_khzniaya.json';

  static const Color _headingPlum = Color(0xFF5B1568);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Simple back-row header, same pattern used across the
            // monetization / boost / premium pages.
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.maybePop(context),
                    child: const Icon(Icons.arrow_back, size: 20),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    featureName,
                    style: GoogleFonts.dmSans(
                      color: Colors.black,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Swap this network URL for a bundled asset, e.g.
                      // Lottie.asset('assets/lottie/coming_soon.json'),
                      // once you have one you like.
                      SizedBox(
                        height: 220,
                        child: Lottie.network(
                          lottieUrl,
                          repeat: true,
                          errorBuilder: (context, error, stackTrace) {
                            // Falls back gracefully if the network
                            // animation can't load (e.g. offline).
                            return const Icon(
                              Icons.hourglass_top_rounded,
                              size: 90,
                              color: _headingPlum,
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'Coming Soon',
                        style: GoogleFonts.dmSans(
                          color: _headingPlum,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        message ??
                            "We're still building $featureName. "
                                "We'll update you soon!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.dmSans(
                          color: Colors.black54,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}