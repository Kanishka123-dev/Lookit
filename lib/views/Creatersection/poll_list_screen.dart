import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:makkalcalendar/Providers/Channelprovider.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetSupport.dart';
import 'package:makkalcalendar/models/game/Pollquestionresponse.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class PollListScreen extends StatefulWidget {
  const PollListScreen({super.key});

  @override
  State<PollListScreen> createState() => _PollListScreenState();
}

class _PollListScreenState extends State<PollListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      context.read<Channelstore>().fetchlistchannelpolls();
    });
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
            // appBar: AppBar(
            //   backgroundColor: bgColor,
            //   elevation: 0,
            //   title: Text(
            //     "Polls",
            //     style: GoogleFonts.poppins(
            //       fontSize: 16,
            //       fontWeight: FontWeight.w600,
            //       color: TextColor,
            //     ),
            //   ),
            // ),
            body: Consumer<Channelstore>(
                builder: (context, channelprovider, child) {
              if (channelprovider.loadinglistchannelpolls) {
                return _PollListShimmer(isDark: isDark);
              }

              if (channelprovider.listchannelpolls.isEmpty) {
                return _PollListEmptyState(
                  isDark: isDark,
                  onRefresh: () async {
                    channelprovider.fetchlistchannelpolls();
                  },
                );
              }

              final items = channelprovider.listchannelpolls;

              return Column(
                children: [
                  SizedBox(
                    height: 40,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: CommonAppBar(title: "Polls"),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        channelprovider.fetchlistchannelpolls();
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final poll = items[index];
                          return PollCard(
                            poll: poll,
                            isDark: isDark,
                            onTap: () {
                              // navigate to poll detail
                            },
                            onShare: () {
                              // trigger share flow
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            }),
          );
        });
  }
}

class _PollListShimmer extends StatelessWidget {
  const _PollListShimmer({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final boxColor = isDark ? const Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor =
        isDark ? const Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
    final baseColor =
        isDark ? const Color(0xFF1C1C22) : const Color(0xFFE9E4E0);
    final highlightColor =
        isDark ? const Color(0xFF2B2B33) : const Color(0xFFF8F5F2);

    return Column(
      children: [
        SizedBox(
          height: 40,
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: 5,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return Shimmer.fromColors(
                baseColor: baseColor,
                highlightColor: highlightColor,
                period: const Duration(milliseconds: 1400),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: boxColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(width: 1, color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(width: 80, height: 10, color: Colors.white),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                          width: double.infinity,
                          height: 14,
                          color: Colors.white),
                      const SizedBox(height: 6),
                      Container(width: 200, height: 14, color: Colors.white),
                      const SizedBox(height: 14),
                      Container(
                          width: double.infinity,
                          height: 8,
                          color: Colors.white),
                      const SizedBox(height: 8),
                      Container(
                          width: double.infinity,
                          height: 8,
                          color: Colors.white),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PollListEmptyState extends StatelessWidget {
  const _PollListEmptyState({
    required this.isDark,
    required this.onRefresh,
  });

  final bool isDark;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final boxColor = isDark ? const Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor =
        isDark ? const Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
    final titleColor =
        isDark ? const Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
    final messageColor =
        isDark ? const Color(0XFF9A9AA5) : const Color(0xFF6B6B6B);
    final iconColor =
        isDark ? const Color(0XFF7E7E8F) : const Color(0XFF595151);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                color: boxColor,
                shape: BoxShape.circle,
                border: Border.all(width: 1, color: borderColor),
              ),
              child: Icon(Icons.poll_outlined, color: iconColor, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              "No polls yet",
              style: GoogleFonts.notoSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Polls you create or follow will show up here.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 12, color: messageColor, height: 1.4),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onRefresh,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF720A84), Color(0xFFCA11EA)],
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.refresh_rounded,
                        color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      "Retry",
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PollCard extends StatelessWidget {
  const PollCard({
    super.key,
    required this.poll,
    required this.isDark,
    this.onTap,
    this.onShare,
  });

  final PollModel poll;
  final bool isDark;
  final VoidCallback? onTap;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final boxColor = isDark ? const Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor =
        isDark ? const Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
    final textColor =
        isDark ? const Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
    final secondaryColor =
        isDark ? const Color(0XFF9A9AA5) : const Color(0xFF6B6B6B);
    final mutedColor =
        isDark ? const Color(0XFF7E7E8F) : const Color(0XFF595151);
    final trackColor =
        isDark ? const Color(0XFF1E1E24) : const Color(0xFFEDEDED);

    final barColor = const Color(0xFF378ADD);
    final barTextColor =
        isDark ? const Color(0xFFB5D4F4) : const Color(0xFF185FA5);

    final active = poll.status == "1" ? true : false;
    final badgeBg = active
        ? (isDark ? const Color(0xFF173404) : const Color(0xFFEAF3DE))
        : boxColor;
    final badgeText = active
        ? (isDark ? const Color(0xFFC0DD97) : const Color(0xFF3B6D11))
        : mutedColor;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: boxColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 1, color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header: avatar + channel name + status badge
            Row(
              children: [
                ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: poll.profileImage!,
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      width: 28,
                      height: 28,
                      color: trackColor,
                    ),
                    errorWidget: (_, __, ___) => CircleAvatar(
                      radius: 14,
                      backgroundColor: trackColor,
                      child: Text(
                        poll.channelName!.isNotEmpty
                            ? poll.channelName![0].toUpperCase()
                            : "?",
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    poll.channelName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: secondaryColor,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    active ? "Active" : "Ended",
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: badgeText,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// Question
            Text(
              poll.question!,
              style: GoogleFonts.notoSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 10),

            /// Options as percentage bars
            ...poll.options!.map((opt) {
              final total = int.tryParse(poll.totalCount ?? '') ?? 0;
              final rawPct = opt.percentOf(total);
              final pct =
                  (rawPct.isNaN || rawPct.isInfinite) ? 0 : rawPct.round();

              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            opt.value!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: secondaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "$pct%",
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: barTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct / 100,
                        minHeight: 6,
                        backgroundColor: trackColor,
                        valueColor: AlwaysStoppedAnimation(barColor),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 8),
            Divider(height: 1, color: borderColor),
            const SizedBox(height: 8),

            /// Footer: votes, shares, end date
            Row(
              children: [
                Icon(Icons.bar_chart_rounded, size: 14, color: mutedColor),
                const SizedBox(width: 4),
                Text(
                  "${poll.totalCount} votes",
                  style: GoogleFonts.poppins(fontSize: 11, color: mutedColor),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: onShare,
                  child: Row(
                    children: [
                      Icon(Icons.share_rounded, size: 14, color: mutedColor),
                      const SizedBox(width: 4),
                      Text(
                        "${poll.share_count} shares",
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: mutedColor),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  "ends ${DateFormat('MMM d').format(DateTime.parse(poll.endDate!))}",
                  style: GoogleFonts.poppins(fontSize: 11, color: mutedColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
