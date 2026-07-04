import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:provider/provider.dart';

class InviteFriendpage extends StatefulWidget {
  const InviteFriendpage({super.key});

  @override
  State<InviteFriendpage> createState() => _InviteFriendpageState();
}

class _InviteFriendpageState extends State<InviteFriendpage> {
  late TextEditingController referralController = TextEditingController();

  @override
  void dispose() {
    referralController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      referralController.text = Constants.strReferralCode;
      context.read<fetchAuthprovider>().fetchreferrals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, isDark, _) {
        final bgColor = AppTheme.backgroundColor(context);
        final primaryText = AppTheme.primaryText(context);
        final appBarColor = AppTheme.backgroundColor(context);

        return Consumer<fetchAuthprovider>(builder: (context, value, child) {
          // if (value.referralLoading) {

          // }
          return Scaffold(
            backgroundColor: bgColor,
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                child: Column(
                  children: [
                    SizedBox(
                      height: 30,
                    ),
                    _TopBar(
                      onBack: () {
                        navigatePop(context);
                      },
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    _InviteAndEarnCoin(Constants.strReferralCode, () {}),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: InviteFrndInfoCard(
                            img: 'assets/images/lookithome/Incentive.png',
                            count: '12',
                            title: 'Total Invites',
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: InviteFrndInfoCard(
                            img: 'assets/images/lookithome/Content.png',
                            count: '700',
                            title: 'Coins Earned',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ContentHeader("SHARE VIA"),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: ShareInformation(
                                img: 'assets/images/lookithome/Whatsapp.png',
                                appName: 'WhatsApp',
                                onTap: () {})),
                        const SizedBox(width: 10),
                        Expanded(
                            child: ShareInformation(
                                img: 'assets/images/lookithome/Telegram.png',
                                appName: 'Telegram',
                                onTap: () {})),
                        const SizedBox(width: 10),
                        Expanded(
                            child: ShareInformation(
                                img: 'assets/images/lookithome/CopyLink.png',
                                appName: 'Copy link',
                                onTap: () {})),
                        const SizedBox(width: 10),
                        Expanded(
                            child: ShareInformation(
                                img: 'assets/images/lookithome/More.png',
                                appName: 'More',
                                onTap: () {})),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _ContentHeader("FRIENDS JOINED"),
                    const SizedBox(height: 10),
                    FriendJoinedCard(
                        initial: "K",
                        name: "Kanishka",
                        joinedDate: "2 Months ago",
                        percent: 60,
                        index: 0),
                    const SizedBox(height: 10),
                    FriendJoinedCard(
                        initial: "S",
                        name: "Reshma",
                        joinedDate: "2 Hours ago",
                        percent: 50,
                        index: 1),
                    const SizedBox(height: 10),
                    FriendJoinedCard(
                        initial: "R",
                        name: "Musica",
                        joinedDate: "2 Weeks ago",
                        percent: 70,
                        index: 2),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Widget _InviteAndEarnCoin(String refercode, VoidCallback copyfunction) {
    return Container(
      height: 200,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        image: DecorationImage(
            image: AssetImage(
              AppImage.invitefrds,
            ),
            fit: BoxFit.cover),
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('★',
              style:
                  GoogleFonts.dmSans(fontSize: 32, color: Color(0xFFF5A623))),
          const SizedBox(height: 5),
          Text(
            'Invite & Earn Coins',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Invite friends to Lookit and earn 50 coins for every successful join',
            textAlign: TextAlign.center,
            style: GoogleFonts.dmSans(
                fontSize: 12, color: Colors.white54, height: 1.5),
          ),
          const SizedBox(height: 8),
          Container(
            height: 48,
            padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
            decoration: BoxDecoration(
              color: const Color(0xFF0D0B1A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF3D2A6A)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    readOnly: false,
                    controller: referralController,
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFB57BFF),
                      letterSpacing: 3,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      hintText: 'Enter code...',
                      hintStyle: GoogleFonts.dmSans(
                          color: Colors.white24,
                          fontSize: 14,
                          letterSpacing: 1),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    final code = referralController.text.trim();
                    if (code.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please enter a referral code')),
                      );
                      return;
                    }
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Code copied!'),
                          duration: Duration(seconds: 1)),
                    );
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('Copy',
                        style: GoogleFonts.dmSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ContentHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.dmSans(
          fontWeight: FontWeight.w900,
          fontSize: 11,
          color: Color(0xFF7B2CBF),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onBack;

  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeStore.isDark;
    final primaryText = isDark ? Colors.white : Colors.black;
    final secondaryText = isDark ? Colors.white70 : Colors.black54;
    final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
    final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
    final borderColor = isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
    final bannerborderColor =
        isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
    final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
    final highlihtColor = isDark ? Color(0XFF555555) : const Color(0xFF555555);
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: boxColor,
          border: Border.all(width: 0.7, color: borderColor)),
      // margin: EdgeInsets.symmetric(horizontal: 15),
      // padding: EdgeInsets.all(3),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                    border: Border.all(
                      width: 0.8,
                      color: borderColor,
                    ),
                    color: boxColor,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.chevron_left, color: TextColor, size: 24),
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Text(
              "Invite Friends",
              style: GoogleFonts.dmSans(
                  color: TextColor, fontSize: 17, fontWeight: FontWeight.w700),
            )
          ]),
    );
  }
}

class InviteFrndInfoCard extends StatelessWidget {
  const InviteFrndInfoCard({
    super.key,
    required this.img,
    required this.count,
    required this.title,
  });

  final String img;
  final String count;
  final String title;

  bool get isColoredImage => img.contains('Content');

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final cardColor = AppTheme.cardColor(context);
    final borderColor = AppTheme.borderColor(context);
    final primaryText = AppTheme.primaryText(context);
    final secondaryText = AppTheme.secondaryText(context);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 50,
            width: 50,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cardColor,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(15),
            ),
            child: (isDark && !isColoredImage)
                ? ColorFiltered(
                    colorFilter:
                        const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                    child: Image.asset(img, fit: BoxFit.contain),
                  )
                : Image.asset(img, fit: BoxFit.contain),
          ),
          const SizedBox(height: 5),
          Text(count,
              style: GoogleFonts.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryText)),
          const SizedBox(height: 5),
          Text(title,
              style: GoogleFonts.dmSans(fontSize: 12, color: secondaryText)),
        ],
      ),
    );
  }
}

// ── Share App Button ─────────────────────────────────────

class ShareInformation extends StatelessWidget {
  const ShareInformation({
    super.key,
    required this.img,
    required this.appName,
    required this.onTap,
  });

  final String img;
  final String appName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final cardColor = AppTheme.cardColor(context);
    final borderColor = AppTheme.borderColor(context);
    final secondaryText = AppTheme.secondaryText(context);
    final isColoredLogo = img.contains('Whatsapp') || img.contains('Telegram');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 26,
              width: 26,
              child: (isDark && !isColoredLogo)
                  ? ColorFiltered(
                      colorFilter:
                          const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                      child: Image.asset(img, fit: BoxFit.contain),
                    )
                  : Image.asset(img, fit: BoxFit.contain),
            ),
            const SizedBox(height: 6),
            Text(
              appName,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(fontSize: 12, color: secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Friends Joined Row ───────────────────────────────────

class FriendJoinedCard extends StatelessWidget {
  const FriendJoinedCard({
    super.key,
    required this.name,
    required this.initial,
    required this.joinedDate,
    required this.percent,
    required this.index,
  });

  final String name;
  final String initial;
  final String joinedDate;
  final int percent;
  final int index;

  static const List<Color> colors = [
    Color(0xFFC084FC),
    Color(0xFF34D399),
    Color(0xFFFBBF24),
    Color(0xFF60A5FA),
  ];

  @override
  Widget build(BuildContext context) {
    final cardColor = AppTheme.cardColor(context);
    final borderColor = AppTheme.borderColor(context);
    final primaryText = AppTheme.primaryText(context);
    final secondaryText = AppTheme.secondaryText(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: const Color(0xFF1A1228),
            child: Text(
              initial,
              style: GoogleFonts.dmSans(
                  fontSize: 14, color: colors[index % colors.length]),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                      color: primaryText,
                      fontSize: 14,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text("Joined",
                        style: GoogleFonts.dmSans(
                            color: secondaryText, fontSize: 12)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        joinedDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                            color: secondaryText, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/images/lookithome/Content.png',
                  height: 28, width: 28),
              const SizedBox(width: 6),
              Text(
                "+$percent",
                style: GoogleFonts.dmSans(
                    color: Color(0xFFFBBF24),
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── AppTheme ─────────────────────────────────────────────

class AppTheme {
  static bool isDark(BuildContext context) => ThemeStore.isDarkNotifier.value;

  static Color cardColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF131316) : Colors.white;

  static Color borderColor(BuildContext context) => isDark(context)
      ? const Color(0xFF1E1E24)
      : const Color.fromARGB(66, 224, 224, 224);

  static Color backgroundColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF0B0B0F) : Colors.white;

  static Color primaryText(BuildContext context) =>
      isDark(context) ? const Color(0xFFDDDDDD) : Colors.black;

  static Color secondaryText(BuildContext context) =>
      isDark(context) ? const Color(0xFF888888) : Colors.grey;
}
