import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Pollvotehiveservice.dart';
import 'package:makkalcalendar/views/lookit/share/LoginBottomSheet.dart';
import 'package:provider/provider.dart';
import 'package:makkalcalendar/models/game/Pollquestionresponse.dart';
import 'package:share_plus/share_plus.dart';

class PollCard extends StatefulWidget {
  final PollModel poll;

  const PollCard({super.key, required this.poll});

  @override
  State<PollCard> createState() => _PollCardState();
}

class _PollCardState extends State<PollCard> {
  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, _) {
        final votedOptionKey =
            PollVoteHiveService.getVotedOption(widget.poll.id!);
        final isVoted = votedOptionKey != null;

        return ValueListenableBuilder(
            valueListenable: ThemeStore.isDarkNotifier,
            builder: (context, value, child) {
              final isDark = ThemeStore.isDark;
              final bgColor =
                  isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);

              final boxColor = isDark
                  ? AppColor.colordarkcontainer
                  : AppColor.colorlightcontainer;
              final borderColor =
                  isDark ? AppColor.colordarkborder : AppColor.colorlightborder;
              final bannerborderColor =
                  isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
              final TextColor =
                  isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
              final desctextColor =
                  isDark ? Color(0XFFCBD5E1) : const Color(0xFF1B1B1B);
              final highlihtColor =
                  isDark ? Color(0XFF555555) : const Color(0xFF555555);
              final IconColor =
                  isDark ? Color(0XFF7E7E8F) : const Color(0XFF595151);

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: borderColor,
                    width: 0.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.poll.question ?? '',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                        color: ThemeStore.isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...widget.poll.options!.map((option) {
                      final isMyVote = votedOptionKey == option.key;

                      return PollOptionTile(
                        option: option,
                        hasVoted: isVoted,
                        isMyVote: isMyVote,
                        totalCount:
                            int.tryParse(widget.poll.totalCount ?? '0') ?? 0,
                        onTap: () {
                          String typeOf;

                          if (votedOptionKey == null) {
                            typeOf = "increment";
                          } else if (votedOptionKey == option.key) {
                            typeOf = "decrement";
                          } else {
                            typeOf = "change";
                          }

                          if (typeOf == "change") {
                            provider.votechange(
                              pollId: widget.poll.id!,
                              oldKey:
                                  votedOptionKey!, // old selected option key
                              newKey: option.key!, // new selected option key
                            );
                          } else {
                            provider.votePoll(
                              pollId: widget.poll.id!,
                              optionKey: option.key!,
                              typeof: typeOf,
                            );
                          }
                        },
                      );
                    }),
                    SizedBox(
                      height: 15,
                      child: Divider(
                        endIndent: 5,
                        indent: 5,
                        height: 1,
                        color: ThemeStore.isDark
                            ? AppColor.colordarkborder
                            : AppColor.colorlightborder,
                      ),
                    ),
                    _PollFooter(poll: widget.poll, hasVoted: isVoted),
                  ],
                ),
              );
            });
      },
    );
  }
}

// ── Footer: vote count + hint ───────────────────────────────────────────────
class _PollFooter extends StatefulWidget {
  final PollModel poll;
  final bool hasVoted;
  const _PollFooter({required this.poll, required this.hasVoted});

  @override
  State<_PollFooter> createState() => _PollFooterState();
}

class _PollFooterState extends State<_PollFooter> {
  showLoginBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoginBottomSheet(),
    );
  }

  Widget _divider() {
    return VerticalDivider(
      width: 1,
      endIndent: 2,
      thickness: 1,
      color: ThemeStore.isDark
          ? AppColor.colordarkborder
          : AppColor.colorlightborder,
    );
  }

  Future<void> apisharecountadd(String postId) async {
    print(postId);
    print("share count Added added");
    APIServices().fetchpollsharecountadd(postId);
  }

  Future<void> sharePoll() async {
    final String question = widget.poll.question ?? "Vote in this poll";
    final String creator = widget.poll.channelName ?? "Readers";
    final String link = widget.poll.blog_url ?? "";

    final String shareText = '''
🗳️ *Poll Time!*
$question
👥 Cast your vote and see what others think.
📢 Created by: $creator
👉 Vote Now:
$link
#Poll #Readers
''';

    apisharecountadd(link);

    await Share.share(
      shareText,
      subject: question,
    );
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.4);
    final bool loggedin = AppSettingsHiveService.getLoggedIn();
    return Column(
      children: [
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 2,
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // /// COMMENT
                // Expanded(
                //   flex: 3,
                //   child: InkWell(
                //     onTap: () {},
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [],
                //     ),
                //   ),
                // ),

                Expanded(
                    flex: 2,
                    child: Row(
                      children: [
                        if (!widget.hasVoted)
                          Text(
                            'Tap to vote',
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: ThemeStore.isDark
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        if (widget.hasVoted)
                          Row(
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  size: 12,
                                  color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 3),
                              Text(
                                'You voted',
                                style: GoogleFonts.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: ThemeStore.isDark
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ],
                          ),
                      ],
                    )),

                _divider(),

                Expanded(
                  flex: 2,
                  child: InkWell(
                    onTap: () async {
                      sharePoll();
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          AppImage.ic_share_post,
                          color: ThemeStore.isDark
                              ? Color(0XFFBCBCBC)
                              : Color(0xFF7E7E7E),
                          height: 20,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formatCount(int.parse(widget.poll.share_count!)),
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: ThemeStore.isDark
                                ? Color(0XFFBCBCBC)
                                : Color(0xFF7E7E7E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                _divider(),

                /// MORE
                Expanded(
                  flex: 2,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 13,
                        color: ThemeStore.isDark ? Colors.white : Colors.black,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.poll.totalCount} vote${widget.poll.totalCount != 1 ? 's' : ''}',
                        style: GoogleFonts.dmSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color:
                              ThemeStore.isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Widget _verticldivider() {
  return Divider(
    indent: 10,
    endIndent: 10,
    thickness: 1,
    color: ThemeStore.isDark
        ? AppColor.colordarkborder
        : AppColor.colorlightborder,
  );
}

// class Polltop extends StatefulWidget {
//   final PollModel poll;
//   final bool hasVoted;
//   const Polltop({required this.poll, required this.hasVoted});

//   @override
//   State<Polltop> createState() => _PolltopState();
// }

// class _PolltopState extends State<Polltop> {
//   showLoginBottomSheet() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => const LoginBottomSheet(),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final muted = Theme.of(context).colorScheme.onSurface.withOpacity(0.4);
//     final bool loggedin = AppSettingsHiveService.getLoggedIn();
//     return Column(
//       children: [
//         Container(
//           height: 40,
//           padding: const EdgeInsets.symmetric(
//             horizontal: 4,
//             vertical: 2,
//           ),
//           child: IntrinsicHeight(
//             child: Row(
//               children: [
//                 // /// COMMENT
//                 // Expanded(
//                 //   flex: 3,
//                 //   child: InkWell(
//                 //     onTap: () {},
//                 //     child: Row(
//                 //       mainAxisAlignment: MainAxisAlignment.center,
//                 //       children: [],
//                 //     ),
//                 //   ),
//                 // ),

//                 Expanded(
//                     flex: 2,
//                     child: Row(
//                       children: [
//                         if (!widget.hasVoted)
//                           Text(
//                             'Tap to vote',
//                             style: GoogleFonts.dmSans(
//                               fontSize: 15,
//                               fontWeight: FontWeight.w500,
//                               color: ThemeStore.isDark
//                                   ? Colors.white
//                                   : Colors.black,
//                             ),
//                           ),
//                         if (widget.hasVoted)
//                           Row(
//                             children: [
//                               Icon(Icons.check_circle_rounded,
//                                   size: 12,
//                                   color: Theme.of(context).colorScheme.primary),
//                               const SizedBox(width: 3),
//                               Text(
//                                 'You voted',
//                                 style: GoogleFonts.dmSans(
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w500,
//                                   color: ThemeStore.isDark
//                                       ? Colors.white
//                                       : Colors.black,
//                                 ),
//                               ),
//                             ],
//                           ),
//                       ],
//                     )),

//                 _divider(),

//                 Expanded(
//                   flex: 2,
//                   child: InkWell(
//                     onTap: () async {
//                       sharePoll();
//                     },
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SvgPicture.asset(
//                           AppImage.ic_share_post,
//                           color: ThemeStore.isDark
//                               ? Color(0XFFBCBCBC)
//                               : Color(0xFF7E7E7E),
//                           height: 20,
//                         ),
//                         const SizedBox(width: 5),
//                         Text(
//                           formatCount(int.parse(widget.poll.id!)),
//                           style: GoogleFonts.poppins(
//                             fontSize: 13,
//                             color: ThemeStore.isDark
//                                 ? Color(0XFFBCBCBC)
//                                 : Color(0xFF7E7E7E),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 _divider(),

//                 /// MORE
//                 Expanded(
//                   flex: 2,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.people_outline,
//                         size: 13,
//                         color: ThemeStore.isDark ? Colors.white : Colors.black,
//                       ),
//                       const SizedBox(width: 4),
//                       Text(
//                         '${widget.poll.totalCount} vote${widget.poll.totalCount != 1 ? 's' : ''}',
//                         style: GoogleFonts.dmSans(
//                           fontSize: 15,
//                           fontWeight: FontWeight.w500,
//                           color:
//                               ThemeStore.isDark ? Colors.white : Colors.black,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

class PopupPollCard extends StatefulWidget {
  final PollModel poll;

  const PopupPollCard({super.key, required this.poll});

  @override
  State<PopupPollCard> createState() => _PopupPollCardState();
}

class _PopupPollCardState extends State<PopupPollCard> {
  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, provider, _) {
        final votedOptionKey =
            PollVoteHiveService.getVotedOption(widget.poll.id!);
        final isVoted = votedOptionKey != null;

        return ValueListenableBuilder(
            valueListenable: ThemeStore.isDarkNotifier,
            builder: (context, value, child) {
              final isDark = ThemeStore.isDark;
              final bgColor =
                  isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);

              final boxColor = isDark
                  ? AppColor.colordarkcontainer
                  : AppColor.colorlightcontainer;
              final borderColor =
                  isDark ? AppColor.colordarkborder : AppColor.colorlightborder;
              final bannerborderColor =
                  isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
              final TextColor =
                  isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
              final desctextColor =
                  isDark ? Color(0XFFCBD5E1) : const Color(0xFF1B1B1B);
              final highlihtColor =
                  isDark ? Color(0XFF555555) : const Color(0xFF555555);
              final IconColor =
                  isDark ? Color(0XFF7E7E8F) : const Color(0XFF595151);

              return Container(
                // margin: const EdgeInsets.symmetric(vertical: 8),
                // padding: EdgeInsets.all(8),
                // decoration: BoxDecoration(
                //   color: boxColor,
                //   borderRadius: BorderRadius.circular(14),
                //   border: Border.all(
                //     color: borderColor,
                //     width: 0.5,
                //   ),
                // ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.poll.question ?? '',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                        color: ThemeStore.isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...widget.poll.options!.map((option) {
                      final isMyVote = votedOptionKey == option.key;

                      return PollOptionTile(
                        option: option,
                        hasVoted: isVoted,
                        isMyVote: isMyVote,
                        totalCount:
                            int.tryParse(widget.poll.totalCount ?? '0') ?? 0,
                        onTap: () {
                          String typeOf;

                          if (votedOptionKey == null) {
                            typeOf = "increment";
                          } else if (votedOptionKey == option.key) {
                            typeOf = "decrement";
                          } else {
                            typeOf = "change";
                          }

                          if (typeOf == "change") {
                            provider.votechange(
                              pollId: widget.poll.id!,
                              oldKey:
                                  votedOptionKey!, // old selected option key
                              newKey: option.key!, // new selected option key
                            );
                          } else {
                            provider.votePoll(
                              pollId: widget.poll.id!,
                              optionKey: option.key!,
                              typeof: typeOf,
                            );
                          }
                        },
                      );
                    }),
                  ],
                ),
              );
            });
      },
    );
  }
}

// class PollOptionTile extends StatelessWidget {
//   final PollOption option;
//   final bool hasVoted;
//   final bool isMyVote;

//   final int totalCount;
//   final VoidCallback onTap;

//   const PollOptionTile({
//     super.key,
//     required this.option,
//     required this.hasVoted,
//     required this.isMyVote,
//     required this.totalCount,
//     required this.onTap,
//   });

//   double get _percentage {
//     final optionCount = int.tryParse(option.count ?? '0') ?? 0;

//     if (totalCount <= 0) return 0.0;

//     return (optionCount / totalCount).clamp(0.0, 1.0);
//   }

//   String get _pct {
//     final value = _percentage * 100;
//     return value.toStringAsFixed(1);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final primary = theme.colorScheme.primary;
//     final surface = theme.colorScheme.surface;
//     final onSurface = theme.colorScheme.onSurface;

//     final borderColor = isMyVote
//         ? AppColor.colorsecondPrimary
//         : theme.dividerColor.withOpacity(0.35);

//     final borderWidth = isMyVote ? 1.5 : 0.5;

//     final fillColor = isMyVote
//         ? AppColor.colorsecondPrimary.withOpacity(0.5)
//         : onSurface.withOpacity(0.05);

//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         curve: Curves.easeOut,
//         margin: const EdgeInsets.only(bottom: 8),
//         height: 48,
//         decoration: BoxDecoration(
//           color: surface,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: borderColor,
//             width: borderWidth,
//           ),
//         ),
//         clipBehavior: Clip.hardEdge,
//         child: Stack(
//           children: [
//             if (hasVoted)
//               AnimatedFractionallySizedBox(
//                 duration: const Duration(milliseconds: 500),
//                 curve: Curves.easeOut,
//                 widthFactor: _percentage,
//                 heightFactor: 1.0,
//                 alignment: Alignment.centerLeft,
//                 child: Container(color: fillColor),
//               ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               child: Row(
//                 children: [
//                   AnimatedSize(
//                     duration: const Duration(milliseconds: 200),
//                     child: isMyVote
//                         ? Container(
//                             width: 8,
//                             height: 8,
//                             margin: const EdgeInsets.only(right: 8),
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: primary,
//                             ),
//                           )
//                         : const SizedBox.shrink(),
//                   ),
//                   Expanded(
//                     child: Text(
//                       option.value ?? '',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight:
//                             isMyVote ? FontWeight.w600 : FontWeight.w400,
//                         color: onSurface,
//                       ),
//                     ),
//                   ),
//                   AnimatedSwitcher(
//                     duration: const Duration(milliseconds: 250),
//                     child: hasVoted
//                         ? Text(
//                             '$_pct%',
//                             key: ValueKey('pct_${option.key}_$_pct'),
//                             style: TextStyle(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: isMyVote
//                                   ? primary
//                                   : onSurface.withOpacity(0.45),
//                             ),
//                           )
//                         : const SizedBox.shrink(),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class PollOptionTile extends StatelessWidget {
  final PollOption option;
  final bool hasVoted;
  final bool isMyVote;
  final int totalCount;
  final VoidCallback onTap;

  const PollOptionTile({
    super.key,
    required this.option,
    required this.hasVoted,
    required this.isMyVote,
    required this.totalCount,
    required this.onTap,
  });

  double get _percentage {
    final optionCount = int.tryParse(option.count ?? '0') ?? 0;
    if (totalCount <= 0) return 0.0;
    return (optionCount / totalCount).clamp(0.0, 1.0);
  }

  String get _pct => (_percentage * 100).toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;

    final green = const Color(0xFF16A34A);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              // margin: const EdgeInsets.only(bottom: 10),
              height: 52,
              decoration: BoxDecoration(
                color: isMyVote
                    ? green.withOpacity(0.16)
                    : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isMyVote
                      ? green.withOpacity(0.85)
                      : Colors.white.withOpacity(0.20),
                  width: isMyVote ? 1.4 : 0.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isMyVote
                        ? green.withOpacity(0.20)
                        : Colors.black.withOpacity(0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              clipBehavior: Clip.hardEdge,
              child: Stack(
                children: [
                  if (hasVoted)
                    AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      widthFactor: _percentage,
                      heightFactor: 1,
                      alignment: Alignment.centerLeft,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isMyVote
                                ? [
                                    green.withOpacity(0.45),
                                    green.withOpacity(0.22),
                                  ]
                                : [
                                    Colors.white.withOpacity(0.12),
                                    Colors.white.withOpacity(0.04),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    child: Row(
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: isMyVote
                              ? Container(
                                  key: const ValueKey("selected"),
                                  width: 18,
                                  height: 18,
                                  margin: const EdgeInsets.only(right: 9),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: green,
                                    boxShadow: [
                                      BoxShadow(
                                        color: green.withOpacity(0.45),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        Expanded(
                          child: Text(
                            option.value ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight:
                                  isMyVote ? FontWeight.w700 : FontWeight.w500,
                              color: ThemeStore.isDark
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                        ),
                        if (hasVoted)
                          Text(
                            '$_pct%',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isMyVote
                                  ? green
                                  : ThemeStore.isDark
                                      ? Colors.white
                                      : Colors.black,
                            ),
                          ),
                      ],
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
}
