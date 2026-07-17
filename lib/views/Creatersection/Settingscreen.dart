import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive/hive.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/hive/Hivekeys.dart';
import 'package:makkalcalendar/hive/Readinghistory.dart';
import 'package:makkalcalendar/hive/SavedArticlesPage.dart';
import 'package:makkalcalendar/onboard/lookitlogin.dart/Lookitnewslogin.dart';
import 'package:makkalcalendar/views/Creatersection/InviteFriendpage.dart';
import 'package:makkalcalendar/views/Creatersection/Languageseletionscreen.dart';
import 'package:makkalcalendar/views/lookit2.0/Mainpage.dart';
import 'package:provider/provider.dart';

class SettingsScreenpage extends StatefulWidget {
  const SettingsScreenpage({super.key});

  @override
  State<SettingsScreenpage> createState() => _SettingsScreenpageState();
}

class _SettingsScreenpageState extends State<SettingsScreenpage> {
  int? _selectedTab;
  final List<String> _tabs = ['Dark Mode', 'Light Mode'];

  bool notificationsEnabled = true;
  bool dataSaver = true;
  bool autoplayVideos = false;

  String Stroage = "0 mb";
  String followedCreatorCount = "0";

  Future<void> loadData() async {
    ReadingHistoryHiveService.refreshStorageSize();
    final historystorage =
        await ReadingHistoryHiveService.getHistoryStorageSize();
    bool playvideos = AppSettingsHiveService.getAutoPlay();
    bool datasaverload = AppSettingsHiveService.getDataSaver();
    PreferenceManager.isNotificationEnabled().then((value) async {
      setState(() {
        notificationsEnabled = value;
      });
    });
    if (!mounted) return;

    setState(() {
      Stroage = historystorage.toString();
      dataSaver = datasaverload;
      autoplayVideos = playvideos;
    });
  }

  @override
  void initState() {
    super.initState();
    loadData();
    (_selectedTab = ThemeStore.isDarkNotifier.value ? 0 : 1);
  }

  final List<_SettingcontItem> menuItems2 = [
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    // _SettingcontItem(Icons.notifications_none, "Notification"),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    // _SettingcontItem(Icons.local_offer_outlined, "Earn Coins"),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
  ];

  final List<_SettingcontItem> menuItems3 = [
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    // _SettingcontItem(Icons.notifications_none, "Notification"),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
    // _SettingcontItem(Icons.local_offer_outlined, "Earn Coins"),
    _SettingcontItem(
        icon: Color(0xFF1A1228), svg: "", title: "", description: ""),
  ];

  Future<void> updatePushNotification(bool value) async {
    debugPrint("notification update");
    if (value) {
      await PreferenceManager.setPrefString(
          PreferenceManager.PREF_PUSH_NOTIFICATION, "1");
      await FirebaseMessaging.instance.subscribeToTopic("MakkalCalendar");
      await FirebaseMessaging.instance.subscribeToTopic("MPeoplesNEWS");
    } else {
      await PreferenceManager.setPrefString(
          PreferenceManager.PREF_PUSH_NOTIFICATION, "0");
      await FirebaseMessaging.instance.unsubscribeFromTopic("MakkalCalendar");
      await FirebaseMessaging.instance.unsubscribeFromTopic("MPeoplesNEWS");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, isDark, _) {
        final isDark = ThemeStore.isDark;
        final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
        final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
        final borderColor =
            isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
        final bannerborderColor =
            isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
        final TextColor = isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
        final highlihtColor =
            isDark ? Color(0XFF555555) : const Color(0xFF555555);

        return Scaffold(
          backgroundColor: bgColor,
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  SizedBox(
                    height: 25,
                  ),
                  _TopBar(
                    onBack: () {
                      navigatePop(context);
                    },
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  // ── APPEARANCE ──────────────────────────────
                  _sectionHeader("APPEARANCE"),
                  const SizedBox(height: 15),
                  _buildTabBar(
                    isDark,
                    SettingsThemes.cardColor(context),
                    SettingsThemes.borderColor(context),
                  ),
                  const SizedBox(height: 15),

                  // ── GENERAL ─────────────────────────────────
                  _sectionHeader("GENERAL"),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: SettingsThemes.cardColor(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: SettingsThemes.borderColor(context),
                      ),
                    ),
                    child: Column(
                      children: [
                        _settingRow(
                          context,
                          title: "Language",
                          backcolor: Color(0xFF1A1228),
                          subtitle: "App display language",
                          svgname: "assets/images/svg/language.svg",
                          trailing: GestureDetector(
                            onTap: () {
                              navigatePush(context, LanguageScreen());
                            },
                            child: Text(
                              Constants.Applanguage,
                              style: GoogleFonts.dmSans(
                                color: Color(0xFFB300FF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: borderColor,
                          // indent: 10,
                          // endIndent: 10,
                        ),
                        _settingRow(
                          context,
                          title: "Notifications",
                          subtitle: "Push & in-app alerts",
                          backcolor: Color(0xFF1A1500),
                          svgname: "assets/images/svg/Notifications.svg",
                          trailing: _buildSwitch(
                            value: notificationsEnabled,
                            onChanged: (val) async {
                              updatePushNotification(val);
                              setState(() {
                                notificationsEnabled = val;
                              });
                            },
                          ),
                        ),
                        // Divider(
                        //   height: 1,
                        //   thickness: 1,
                        //   color: borderColor,
                        //   // indent: 10,
                        //   // endIndent: 10,
                        // ),
                        // _settingRow(context,
                        //     title: "Referral",
                        //     subtitle: "Invite Friends",
                        //     backcolor: Color(0xFF0F1420),
                        //     svgname: "assets/images/svg/follwlist.svg",
                        //     trailing: GestureDetector(
                        //       onTap: () {
                        //         navigatePush(context, InviteFriendpage());
                        //       },
                        //       child: Icon(Icons.arrow_forward_ios,
                        //           color: highlihtColor),
                        //     )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  _sectionHeader("MEDIA & DATA"),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: SettingsThemes.cardColor(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: SettingsThemes.borderColor(context),
                      ),
                    ),
                    child: Column(
                      children: [
                        _settingRow(
                          context,
                          title: "Data Saver",
                          backcolor: Color(0xFF1A0F10),
                          svgname: "assets/images/svg/Datasaver.svg",
                          subtitle: "Reduce data usage",
                          trailing: _buildSwitch(
                            value: dataSaver,
                            onChanged: (val) async {
                              await AppSettingsHiveService.setDataSaver(val);
                              setState(() => dataSaver = val);
                            },
                          ),
                        ),
                        _settingRow(
                          context,
                          title: "Autoplay Videos",
                          subtitle: "Wi-Fi only and always",
                          svgname: "assets/images/svg/Autoplay.svg",
                          backcolor: Color(0xFF1A1228),
                          trailing: _buildSwitch(
                              value: autoplayVideos,
                              onChanged: (val) async {
                                await AppSettingsHiveService.setAutoPlay(val);
                                setState(() => autoplayVideos = val);
                              }),
                        ),
                        ValueListenableBuilder<String>(
                          valueListenable:
                              ReadingHistoryHiveService.storageNotifier,
                          builder: (context, storage, child) {
                            return _settingRow(
                              context,
                              title: "Clear Cache",
                              subtitle: "Free up $storage",
                              svgname: "assets/images/svg/clearcache.svg",
                              backcolor: const Color(0xFF1A1500),
                              trailing: GestureDetector(
                                onTap: () {
                                  customDoubleButtonPopup(
                                    context: context,
                                    strTitle: "Clear Cache",
                                    strMessage: "Clear all history details",
                                    yesButtonName: "Clear",
                                    noButtonName: "Cancel",
                                    yesCallBack: (context) {
                                      ReadingHistoryHiveService.clearHistory();
                                    },
                                    noCallBack: (context) => null,
                                  );
                                },
                                child: Icon(
                                  Icons.arrow_forward_ios,
                                  color: highlihtColor,
                                ),
                              ),
                            );
                          },
                        )
                        // _settingRow(
                        //   context,
                        //   title: "Clear Cache",
                        //   subtitle: "Free up $Stroage",
                        //   svgname: "assets/images/svg/clearcache.svg",
                        //   backcolor: Color(0xFF1A1500),
                        //   trailing: GestureDetector(
                        //     onTap: () {
                        //       customDoubleButtonPopup(
                        //           context: context,
                        //           strTitle: "Clear Cache",
                        //           strMessage: "Clear all history details",
                        //           yesButtonName: "Clear",
                        //           noButtonName: "Cancel",
                        //           yesCallBack: (context) {
                        //             ReadingHistoryHiveService.clearHistory();
                        //           },
                        //           noCallBack: (context) => null);
                        //     },
                        //     child: Icon(Icons.arrow_forward_ios,
                        //         color: highlihtColor),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  _sectionHeader("ACCOUNT"),
                  const SizedBox(height: 10),
                  _buildAccountSection(),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () async {
                      customDoubleButtonPopup(
                        context: context,
                        strTitle: "Logout",
                        strMessage: "Are you sure want to logout?",
                        yesButtonName: "Yes",
                        noButtonName: "Cancel",
                        yesCallBack: (conte) {
                          context.read<fetchAuthprovider>().clearUser();
                          navigatePushAndRemoveUntil(
                              context, Lookitnewslogin());
                        },
                        noCallBack: (context) => null,
                      );
                    },
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A1010),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF2A1010)),
                      ),
                      child: Center(
                        child: Text(
                          "Logout",
                          style: GoogleFonts.dmSans(
                            color: Color(0xFFF87171),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // _inviteFriends(),
                  // const SizedBox(height: 10),
                  // // _lookit(AppColor.secondaryText(context)),
                  // const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Section Header ───────────────────────────────────────
  Widget _sectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.dmSans(
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: Color(0XFF555555),
        ),
      ),
    );
  }

  // ── Appearance Tab Bar ───────────────────────────────────
  Widget _buildTabBar(bool isDark, Color cardColor, Color borderColor) {
    return SizedBox(
      width: double.infinity,
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final isSelected = _selectedTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedTab = index);

                ThemeStore.setDark(index == 0);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                        )
                      : null,
                  color: isSelected ? null : cardColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : borderColor,
                  ),
                ),
                child: Center(
                  child: Text(
                    _tabs[index],
                    style: GoogleFonts.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white54 : Colors.black54),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ── Account Section ──────────────────────────────────────
  Widget _buildAccountSection() {
    final items = [
      AccountItem(
          title: "Rate app",
          iconBoxColor: const Color(0xFF0F1A12),
          url: Constants.playStoreURL,
          svgname: "assets/images/svg/star.svg"),
      AccountItem(
          title: "Privacy Policy",
          iconBoxColor: const Color(0xFF1A1228),
          url: "https://lookit.mpeoplesnet.com/privacy-policy",
          svgname: "assets/images/svg/privacypolicy.svg"),
      AccountItem(
          title: "Terms & Conditions",
          iconBoxColor: const Color(0xFF1A1500),
          url: "https://lookit.mpeoplesnet.com/terms-and-conditions",
          svgname: "assets/images/svg/clearcache.svg"),
      AccountItem(
          title: "Temporarily Disable Account",
          iconBoxColor: const Color(0xFF1A1500),
          url: "https://mpeoples.in/delete-account",
          svgname: "assets/images/svg/delete-account.svg"),
      AccountItem(
          title: "Permanently Delete Account",
          iconBoxColor: const Color(0xFF0F1420),
          url: "https://mpeoples.in/delete-account",
          svgname: "assets/images/svg/delete-account.svg"),
    ];

    return Container(
      decoration: BoxDecoration(
        color: SettingsThemes.cardColor(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SettingsThemes.borderColor(context)),
      ),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isLast = index == items.length - 1;

          return GestureDetector(
            onTap: () {
              final url = Uri.parse(item.url);
              launchInBrowser(url);
            },
            child: _accountRow(
              icon: item.svgname,
              iconBoxColor: item.iconBoxColor,
              borderColor: SettingsThemes.borderColor(context),
              dividerColor: SettingsThemes.dividerColor(context),
              title: item.title,
              titleColor: SettingsThemes.primaryText(context),
              showDivider: !isLast,
            ),
          );
        }),
      ),
    );
  }

  // ── Reusable Row ─────────────────────────────────────────
  Widget _settingRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String svgname,
    Color? backcolor,
    Widget? trailing,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 32,
                width: 32,
                padding: EdgeInsets.all(5.0),
                decoration: BoxDecoration(
                  color: backcolor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: SettingsThemes.borderColor(context),
                  ),
                ),
                child: SvgPicture.asset(
                  svgname,
                  height: 15,
                  width: 15,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: SettingsThemes.primaryText(context)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: GoogleFonts.dmSans(
                          fontSize: 10,
                          color: SettingsThemes.secondaryText(context)),
                    ),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ],
    );
  }

  Widget _accountRow({
    required Color iconBoxColor,
    required String icon,
    required Color borderColor,
    required Color dividerColor,
    required String title,
    required Color titleColor,
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: BoxDecoration(
                  color: SettingsThemes.iconBoxColor(context),
                  border: Border.all(
                    color: SettingsThemes.borderColor(context),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SvgPicture.asset(
                  icon,
                  height: 15,
                  width: 15,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(title,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    )),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: dividerColor, indent: 66),
      ],
    );
  }

  Widget _buildSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 55,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          gradient: value
              ? const LinearGradient(
                  colors: [
                    Color(0xFF720A84),
                    Color(0xFFCA11EA),
                  ],
                )
              : const LinearGradient(
                  colors: [
                    Color(0xFF2A2A38),
                    Color(0xFF3A3A4A),
                  ],
                ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _inviteFriends() {
    return GestureDetector(
      onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => InviteFriendpage()));
      },
      child: Container(
        height: 45,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFF2A1010)),
            gradient: LinearGradient(
              colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
            )),
        child: Center(
          child: Text(
            "Invite Friends",
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // ── Footer ───────────────────────────────────────────────
  Widget _lookit(Color textColor) {
    return Center(
      child: Text(
        "Lookit v2.1.0 · Made with love in Tamil Nadu",
        style: GoogleFonts.dmSans(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.normal,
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
              "Settings",
              style: GoogleFonts.dmSans(
                  color: TextColor, fontSize: 17, fontWeight: FontWeight.w700),
            )
          ]),
    );
  }
}

class SettingsThemes {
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

  static Color dividerColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF2A2A35) : const Color(0xFFE5E5E5);

  static Color iconBoxColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF1A1228) : const Color(0xFF1A1228);
}

class _SettingcontItem {
  final Color icon;
  final String title;
  final String svg;
  final String description;

  _SettingcontItem(
      {required this.icon,
      required this.title,
      required this.svg,
      required this.description});
}

class AccountItem {
  final String title;
  final Color iconBoxColor;
  final String url;
  final String svgname;

  AccountItem(
      {required this.title,
      required this.iconBoxColor,
      required this.url,
      required this.svgname});
}
