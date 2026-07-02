import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Core/res/AppColor.dart';
import 'package:makkalcalendar/Providers/Followprovider.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:provider/provider.dart';

class FollowButton extends StatefulWidget {
  final String channelId;
  final double size;
  final String channelName;
  final String? channelImageUrl;
  final String authToken;
  final bool compact;
  final bool impact;
  final Future<void> Function() ontap;

  const FollowButton(
      {super.key,
      required this.channelId,
      this.size = 30,
      required this.channelName,
      this.channelImageUrl,
      required this.authToken,
      this.compact = false,
      this.impact = false,
      required this.ontap});

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _onTap(FollowStore store) async {
    // Bounce animation
    await _animController.forward();
    await _animController.reverse();

    await widget.ontap();
  }

  @override
  Widget build(BuildContext context) {
    // Selector rebuilds ONLY this button when its channelId follow state changes
    return Selector<FollowStore, bool>(
      selector: (_, store) => store.isFollowing(widget.channelId),
      builder: (context, isFollowing, _) {
        final store = context.read<FollowStore>();

        return ScaleTransition(
            scale: _scaleAnim,
            child: widget.compact == true
                ? widget.impact == true
                    ? _FullemptyFollowButton(
                        isFollowing: isFollowing,
                        onTap: () => _onTap(store),
                      )
                    : _CompactFollowButton(
                        size: widget.size,
                        isFollowing: isFollowing,
                        onTap: () => _onTap(store),
                      )
                : _FullFollowButton(
                    isFollowing: isFollowing,
                    onTap: () => _onTap(store),
                  ));
      },
    );
  }
}

// ─── Full button (default) ────────────────────────────────────────────────────

class _FullFollowButton extends StatelessWidget {
  final bool isFollowing;
  final VoidCallback onTap;

  const _FullFollowButton({
    required this.isFollowing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9B30D9);
    const deepPurple = Color(0xFF3C096C);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          gradient: isFollowing
              ? null
              : LinearGradient(
                  colors: [Color(0xFF740A87), Color(0xFFC510E4)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight),
          border: Border.all(
            color: isFollowing ? purple : Colors.transparent,
            width: 0.5,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isFollowing
                    ? Icons.check_rounded
                    : Icons.person_add_alt_1_outlined,
                key: ValueKey(isFollowing),
                size: 15,
                color: isFollowing ? purple : Colors.white,
              ),
            ),
            const SizedBox(width: 5),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isFollowing
                  ? Text(
                      'Following',
                      key: ValueKey(isFollowing),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isFollowing ? purple : Colors.white,
                        letterSpacing: 0.2,
                      ),
                    )
                  : Text(
                      'Follow',
                      key: ValueKey(isFollowing),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isFollowing ? purple : Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Compact button (for tight spaces like list tiles) ────────────────────────

class _CompactFollowButton extends StatelessWidget {
  final bool isFollowing;
  final double size;
  final VoidCallback onTap;

  const _CompactFollowButton({
    required this.isFollowing,
    this.size = 30,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9221A6);

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          return GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: size,
              width: size,
              // padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF12121A) : Color(0xFFF6F6F6),
                border: Border.all(
                  color: isDark ? Color(0xFF232330) : Color(0xFFEAEAEA),
                  width: 0.5,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                child: Icon(
                  isFollowing
                      ? Icons.check_rounded
                      : Icons.person_add_alt_1_outlined,
                  key: ValueKey(isFollowing),
                  size: 18,
                  color: isFollowing ? purple : purple,
                ),
              ),
            ),
          );
        });
  }
}

class _FullemptyFollowButton extends StatelessWidget {
  final bool isFollowing;
  final VoidCallback onTap;

  const _FullemptyFollowButton({
    required this.isFollowing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        height: 25,
        width: double.maxFinite,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: Color(0xFFBA68C8),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isFollowing
                    ? Icons.check_rounded
                    : Icons.person_add_alt_1_outlined,
                key: ValueKey(isFollowing),
                size: 15,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 5),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isFollowing
                  ? Text(
                      'Following',
                      key: ValueKey(isFollowing),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    )
                  : Text(
                      'Follow',
                      key: ValueKey(isFollowing),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
