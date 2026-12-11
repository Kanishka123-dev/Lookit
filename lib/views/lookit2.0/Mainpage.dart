import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart' as admob;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:makkalcalendar/MyHomePage.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppImage.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppDateUtils.dart';
import 'package:makkalcalendar/admob/AdmobHelper.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/core/widgets/WidgetText.dart';
import 'package:makkalcalendar/hive/Findandviewpost.dart';
import 'package:makkalcalendar/hive/article_detail_page.dart';
import 'package:makkalcalendar/models/ResultInfoNotification.dart';
import 'package:makkalcalendar/Providers/PremiumProvider.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/services/Notificationview.dart';
import 'package:makkalcalendar/views/Assets/AssetsDetailsScreen.dart';
import 'package:makkalcalendar/views/Creatersection/CreaterAccount.dart';
import 'package:makkalcalendar/views/InfoNotificationScreen.dart';
import 'package:makkalcalendar/views/Kuduthal/schedule/ScheduleDetailsScreen.dart';
import 'package:makkalcalendar/views/Kuduthal/spiritual/SpiritualDetailsScreen.dart';
import 'package:makkalcalendar/views/WhatsappStatusViewerScreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Accountscreen.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Marriagenatchathiram.dart';
import 'package:makkalcalendar/views/lookit/Astrosection/Numerlogy.dart';
import 'package:makkalcalendar/views/lookit/Calender/CalenderHome.dart';
import 'package:makkalcalendar/views/lookit/Calender/Daycalenderhome.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Fuelprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Goldprice.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Rtodetails.dart';
import 'package:makkalcalendar/views/lookit/Dailyessential/Vegetableprice.dart';
import 'package:makkalcalendar/views/lookit/Notification/Notificationlist.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Monthlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasipalanmain.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Yearlyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/rasicommon.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/sanipeyarchi.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/weeklyrasipalan.dart';
import 'package:makkalcalendar/views/lookit/share/Rewardpopup.dart';
import 'package:makkalcalendar/views/lookit2.0/Feeddesgin.dart';
import 'package:makkalcalendar/views/lookit2.0/NewsPage.dart';
import 'package:makkalcalendar/views/lookit2.0/Paperfoldview.dart';
import 'package:makkalcalendar/views/lookit2.0/Pollfeedcard.dart';
import 'package:makkalcalendar/views/lookit2.0/TrendArticle.dart';
import 'package:makkalcalendar/views/lookit2.0/Trendpost.dart';
import 'package:makkalcalendar/views/lookit2.0/quick_access_bottom_sheet.dart';
import 'package:makkalcalendar/views/lookit/Rasipalan/Rasipalanmain.dart';
import 'package:makkalcalendar/views/lookit/Updates/Updatescreen.dart';
import 'package:makkalcalendar/views/lookit/Accounts/Referrallogin.dart';
import 'package:makkalcalendar/views/MainHomeScreen.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

class Mainpage extends StatefulWidget {
  const Mainpage({super.key});

  @override
  State<Mainpage> createState() => _MainPageState();
}

class _MainPageState extends State<Mainpage> with TickerProviderStateMixin {
  int _selectedIndex = 0;

  int _tabChangesSinceInterstitial = 0;
  static const int _showInterstitialEvery = 3;

  final List<Widget> _pages = [
    const NewsPage(),
    const TrendArticle(),
    const Trendpost(),
    const CreaterAccount(),
  ];

  final List<_NavItem> _navItems = const [
    _NavItem(
      icon: AppImage.lookitBottomHome,
      activeicon: AppImage.lookitBottomactiveHome,
      label: 'Home',
      isFirst: true,
    ),
    _NavItem(
      icon: AppImage.lookitBottomtrending,
      activeicon: AppImage.lookitBottomactivetrending,
      label: 'Article',
      isSecond: true,
    ),
    _NavItem(
      icon: AppImage.lookitBottomcalender,
      activeicon: AppImage.lookitBottommore,
      label: 'Lookit',
      isCenter: true,
    ),
    _NavItem(
      icon: AppImage.lookitBottomupdates,
      activeicon: AppImage.lookitBottomactiveupdates,
      label: 'Update',
      isFourth: true,
    ),
    _NavItem(
      icon: AppImage.lookitBottomaccount,
      activeicon: AppImage.lookitBottommore,
      label: 'More',
      isFifth: true,
    ),
  ];

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      _handleDeepLink();

      if (Constants.isLoggedIn) {
        debugPrint('🔥 MAINPAGE: Fetching Premium Status');

        await context.read<PremiumProvider>().fetchPremiumStatus();

        if (!mounted) return;

        if (!context.read<PremiumProvider>().isPremium) {
          AdMobHelper.loadInterstitialarticle();
        }
      } else {
        AdMobHelper.updatePremiumStatus(false);
        AdMobHelper.loadInterstitialarticle();
      }
    });
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  // void _onNavTapped(int index) {
  //   if (index == 2) {
  //     // _showPollcardPopup();
  //     QuickAccessBottomSheet.show(context);
  //     return;
  //   }
  //   final pageIndex = index < 2 ? index : index - 1;
  //   setState(() => _selectedIndex = pageIndex);
  // }

  void _onNavTapped(int index) {
    if (index == 2) {
      QuickAccessBottomSheet.show(context);
      return;
    }

    final pageIndex = index < 2 ? index : index - 1;

    // Don't show an ad when the same tab is selected.
    if (pageIndex == _selectedIndex) return;

    _tabChangesSinceInterstitial++;

    if (_tabChangesSinceInterstitial >= _showInterstitialEvery) {
      _tabChangesSinceInterstitial = 0;

      AdMobHelper.showInterstitialarticlesection(
        onAdClosed: () {
          if (!mounted) return;

          setState(() {
            _selectedIndex = pageIndex;
          });
        },
      );

      return;
    }

    setState(() {
      _selectedIndex = pageIndex;
    });
  }
  // ── Back / exit dialog ─────────────────────────────────────────────────────

  // Future<bool> _onWillPop() async {
  //   final randomIndex = Random().nextInt(Constants.bottommenus.length);
  //   final shouldExit = await showModalBottomSheet<bool>(
  //     context: context,
  //     isDismissible: true,
  //     backgroundColor: Colors.white,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (_) => Padding(
  //       padding: const EdgeInsets.all(20),
  //       child: Wrap(
  //         children: [
  //           ClipRRect(
  //             borderRadius: BorderRadius.circular(10),
  //             child: Image.asset(Constants.bottommenus[randomIndex]),
  //           ),
  //           const Center(
  //             child: Text(
  //               'Do you want to exit?',
  //               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //             ),
  //           ),
  //           const SizedBox(height: 20),
  //           Row(
  //             children: [
  //               Expanded(
  //                 child: GestureDetector(
  //                   onTap: () => Navigator.of(context).pop(false),
  //                   child: Container(
  //                     margin: const EdgeInsets.all(10),
  //                     height: 50,
  //                     alignment: Alignment.center,
  //                     decoration: BoxDecoration(
  //                       color: AppColor.colorwhite,
  //                       borderRadius: BorderRadius.circular(10),
  //                     ),
  //                     child: Text(
  //                       'Explore',
  //                       style: AppStyle.textStyleSemiBold.copyWith(
  //                         fontSize: 13,
  //                         color: AppColor.colorPrimary,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //               Expanded(
  //                 child: GestureDetector(
  //                   onTap: () => exit(0),
  //                   child: Container(
  //                     margin: const EdgeInsets.all(10),
  //                     height: 50,
  //                     alignment: Alignment.center,
  //                     decoration: BoxDecoration(
  //                       color: AppColor.colorPrimary,
  //                       borderRadius: BorderRadius.circular(10),
  //                       border: Border.all(
  //                         color: AppColor.colorwhite,
  //                         width: 1.0,
  //                       ),
  //                     ),
  //                     child: Text(
  //                       'Exit',
  //                       style: AppStyle.textStyleSemiBold.copyWith(
  //                         fontSize: 13,
  //                         color: AppColor.colorwhite,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  //   return shouldExit ?? false;
  // }

  Future<bool> _onWillPop() async {
    final randomIndex = Random().nextInt(Constants.bottommenus.length);

    final shouldExit = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(Constants.bottommenus[randomIndex]),
            ),
            const Center(
              child: Text(
                'Do you want to exit?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                // EXPLORE: close the sheet, show the ad, stay on the same page
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      debugPrint('EXIT POPUP: Explore tapped');
                      Navigator.of(sheetContext).pop(false);
                      AdMobHelper.showInterstitialarticlesection();
                    },
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColor.colorwhite,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Explore',
                        style: AppStyle.textStyleSemiBold.copyWith(
                          fontSize: 13,
                          color: AppColor.colorPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                // EXIT: close the app
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      debugPrint('EXIT POPUP: Exit tapped');
                      Navigator.of(sheetContext).pop(true);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColor.colorPrimary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColor.colorwhite,
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        'Exit',
                        style: AppStyle.textStyleSemiBold.copyWith(
                          fontSize: 13,
                          color: AppColor.colorwhite,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return shouldExit ?? false;
  }

  Future<void> _handleDeepLink() async {
    final type = Constants.notificationType;
    if (type.isEmpty) {
      await PreferenceManager.getUserInfo();
      return;
    }

    final id = Constants.notificationId;
    final image = Constants.notificationImage;
    final content = Constants.notificationContent;
    Constants.notificationType = '';
    Constants.notificationId = '';
    Constants.notificationImage = '';
    Constants.notificationContent = '';

    print(Constants.notificationType);

    if (!mounted) return;

    switch (type) {
      case 'RASI':
        navigatePush(
          context,
          Panjangamscreen(showBottom: false, title: '', selectedTabIndex: 1),
        );

      case 'INFO-NOTIFICATION':
        navigatePush(context, InfoNotificationScreen(id: id));

      case 'CONTENT':
        _showContentPopup(image: image, content: content);

      case 'ARTICLE':
        navigatePush(context, Feeddesgin(feeddataid: id));
        break;

      case 'DEEPLINK-ARTICLE':
        final provider = context.read<HomeProvider>();
        if (id.isEmpty) return;
        await provider.fetcharticlebyslug(id);
        final article = provider.articlebyslug;
        if (article == null) {
          debugPrint("DEEPLINK ARTICLE null for slug: $id");
          return;
        }

        navigatePush(context, Feeddesgin(feeddataid: article.id!));
        break;

      case 'NEWS-UPDATE':
      case 'DEEPLINK-NEWS-UPDATE':
        navigatePush(context, FoldArticleViewer(initialIndex: 0));

      case 'POSTER':
      case 'DEEPLINK-POST':
        navigatePush(context, FoldArticleViewer(initialIndex: 0));

      case 'NOTIFICATION':
        navigatePush(context, NotificationDetailPage(id: int.parse(id ?? '0')));

      case 'CONTENT-GALLERY':
      case 'CONTENT-WHATSAPP':
        navigatePush(context, AssetsDetailsScreen(id: id));

      case 'DAY-CALENDER':
        navigatePush(
          context,
          DayCalendarHome(
            mainDate: AppDateUtils.getCurrentTime(AppDateUtils.DatePattern10),
          ),
        );

      case 'MARRIAGE-ASPECT':
        navigatePush(context, Marriagenatchathiram());

      case 'NUMERLOGY':
        navigatePush(context, Numerlogy());

      case 'RASIPAGE':
      case 'RASI-PALAN':
        navigatePush(context, Rasipalanmain());

      case 'POLL-QUESTION':
      case 'DEEPLINK-POLL-QUESTION':
        _showPollcardPopup();

      case 'DEEPLINK-SPIRITUAL-INFO':
        navigatePush(
          context,
          SpiritualDetailsScreen(type: id, typeName: content),
        );

      case 'REFERRAL-PAGE':
        navigatePush(context, Referrallogin(id: id));

      case 'DEEPLINK-SCHEDULE-INFO':
        navigatePush(
          context,
          ScheduleDetailsScreen(type: id, typeName: content),
        );

      case 'SANI-PEYARCHI':
        final uri = Uri.parse(content);
        navigatePush(
          context,
          Sanipeyarchi(id: convertToInteger(uri.queryParameters['id'])),
        );

      case 'RASI-COMMON':
        final uri = Uri.parse(content);
        navigatePush(
          context,
          Rasicommon(id: convertToInteger(uri.queryParameters['id'])),
        );

      case 'DEEPLINK-MONTHRASI-PALAN':
        final parts = content.split('/');
        navigatePush(
          context,
          Monthlyrasipalan(
            date: parts[parts.length - 2],
            rasiid: parts[parts.length - 1],
            title: 'monthrasipalan',
          ),
        );

      case 'DEEPLINK-YEARRASI-PALAN':
        final parts = content.split('/');
        navigatePush(
          context,
          Yearlyrasipalan(
            date: parts[parts.length - 2],
            rasiid: parts[parts.length - 1],
            title: 'yearrasipalan',
          ),
        );

      case 'DEEPLINK-WEEKLYRASI-PALAN':
        final parts = content.split('/');
        navigatePush(
          context,
          Weeklyrasipalan(
            date: parts[parts.length - 2],
            rasiid: parts[parts.length - 1],
            title: 'weeklyrasipalan',
          ),
        );
    }
  }

  void _showPollcardPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 18),
            child: Consumer<HomeProvider>(
              builder: (_, p, __) {
                if (p.pollbyslugLoading || p.pollbyidLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: ThemeStore.isDark
                        ? const Color(0XFF0B0B0F)
                        : const Color(0xFFF8F4F1),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: ThemeStore.isDark
                          ? const Color(0xFF2A2A35)
                          : const Color(0xFFE7DED8),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(dialogContext),
                            child: Container(
                              height: 35,
                              width: 35,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: Color(0xFFF6F6F6),
                                shape: BoxShape.circle,
                                border: Border.all(color: Color(0xFFEAEAEA)),
                              ),
                              child: Image.asset(
                                "assets/images/lookithome/Closecircle.png",
                              ),
                            ),
                          ),
                        ),
                        Image.asset(
                          AppImage.lookitlogotext,
                          height: 55,
                          width: 90,
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0xFFF58529),
                                Color(0xFFDD2A7B),
                                Color(0xFF8134AF),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                color: Colors.amber,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                "ஒரு நிமிடம்... உங்கள் பதில்?",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        PopupPollCard(poll: p.pollbyslug!),
                        const SizedBox(height: 22),
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogContext),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF730A85),
                                  Color.fromARGB(255, 155, 12, 181),
                                  Color.fromARGB(255, 168, 14, 195),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              Constants.Applanguage == "English"
                                  ? "Submit"
                                  : "சமர்ப்பிக்கவும்",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showContentPopup({required String image, required String content}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        surfaceTintColor: AppColor.colorWhite,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            appText(text: 'Lookit', style: AppStyle.txtTitle),
            const SizedBox(height: 10),
            if (image.isNotEmpty && image != 'no-image')
              Container(
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(image: NetworkImage(image)),
                ),
              ),
            const SizedBox(height: 10),
            appText(
              text: content,
              style: AppStyle.txtFieldValue,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _PopupButton(
                    label: 'Ok',
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── API ────────────────────────────────────────────────────────────────────

  Future<void> _refreshUserInfo() async {
    final value = await APIServices().getAccessUserInfo();
    if (!mounted) return;

    if (value.code != 200) {
      Vibration.vibrate();
      failedSnackBar(
        context: context,
        strMessage: 'Failed to refresh user info',
      );
      return;
    }

    Constants.userInfo = value.data[0];
    final u = Constants.userInfo;

    await PreferenceManager.updateUserInfo(
      formatResponseData(u.id.toString()),
      formatResponseData(u.name.toString()),
      formatResponseData(u.mobile.toString()),
      formatResponseData(u.email.toString()),
      formatResponseData(u.dob.toString()),
      formatResponseData(u.referalCode.toString()),
      formatResponseData(u.couponExist.toString()),
      formatResponseData(u.userRights.toString()),
      formatResponseData(u.contentRequest.toString()),
      formatResponseData(u.userRole.toString()),
      formatResponseData(u.profileImage.toString()),
      formatResponseData(u.gender.toString()),
      formatResponseData(u.marriagestatus.toString()),
      formatResponseData(u.district.toString()),
      formatResponseData(u.city.toString()),
      formatResponseData(u.rasi.toString()),
      formatResponseData(u.natchathiram.toString()),
      formatResponseData(u.isCreater.toString()),
    );

    await PreferenceManager.getUserInfo();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) exit(0);
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        extendBody: true,
        body: IndexedStack(index: _selectedIndex, children: _pages),
        bottomNavigationBar: CustomBottomNavBar(
          selectedIndex: _selectedIndex < 2
              ? _selectedIndex
              : _selectedIndex + 1,
          navItems: _navItems,
          onItemTapped: _onNavTapped,
        ),
      ),
    );
  }
}

class _PopupButton extends StatelessWidget {
  const _PopupButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColor.colorPrimary,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColor.colorPrimary, width: 0.5),
            borderRadius: BorderRadius.circular(5),
          ),
          child: appText(
            text: label,
            textAlign: TextAlign.center,
            style: AppStyle.txtFieldHeader.copyWith(
              fontSize: 13,
              color: AppColor.colorWhite,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String icon;
  final String activeicon;
  final String label;
  final bool isCenter;
  final bool isFirst;
  final bool isSecond;
  final bool isFourth;
  final bool isFifth;

  const _NavItem({
    required this.icon,
    required this.activeicon,
    required this.label,
    this.isCenter = false,
    this.isFirst = false,
    this.isSecond = false,
    this.isFourth = false,
    this.isFifth = false,
  });
}

// ---------------------------------------------------------------------------
// Custom bottom nav bar
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// Custom bottom nav bar
// ---------------------------------------------------------------------------
class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final List<_NavItem> navItems;
  final ValueChanged<int> onItemTapped;

  static const Color _barColor = Color(0xFF3C096C);
  static const Color _purple = Color(0xFF9B30D9);
  static const double _barHeight = 85.0;

  // static const double _centerButtonSize = .0;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.navItems,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    final double screenWidth = MediaQuery.of(context).size.width;

    final double screenheight = MediaQuery.of(context).size.height;

    double clipHeight = screenheight * 0.11;

    if (screenheight < 125) {
      clipHeight = screenheight * 0.10;
    }

    final _centerButtonSize = screenWidth * 0.15;

    return SizedBox(
      height: _barHeight + bottomPadding + _centerButtonSize / 2,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          /// SAFE AREA COLOR ONLY
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(height: bottomPadding, color: _barColor),
          ),

          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: RPSCustomClipper(
                // screenWidth: MediaQuery.of(context).size.width,
              ),
              child: Container(
                width: screenWidth,
                height: clipHeight + bottomPadding,
                color: _barColor,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomPadding),
                  child: Row(
                    children: List.generate(navItems.length, (index) {
                      final item = navItems[index];

                      if (item.isCenter) {
                        return Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                item.label,
                                style: GoogleFonts.inter(
                                  color: const Color(0xFFc8bfd3),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        );
                      }

                      final bool nudgeDown = item.isSecond || item.isFourth;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: nudgeDown ? 14 : 0),
                          child: _NavBarItem(
                            icon: item.icon,
                            activeicon: item.activeicon,
                            label: item.label,
                            isSelected: selectedIndex == index,
                            onTap: () => onItemTapped(index),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),

          // /// CENTER BUTTON
          // Positioned(
          //   bottom: _barHeight - _centerButtonSize / 1.2 + bottomPadding,
          //   child: GestureDetector(
          //     onTap: () => onItemTapped(2),
          //     child: Container(
          //       width: _centerButtonSize,
          //       height: _centerButtonSize,
          //       decoration: const BoxDecoration(
          //         color: _purple,
          //         shape: BoxShape.circle,
          //       ),
          //       child: Image.asset(
          //         AppImage.lookitBottomcalender,
          //         fit: BoxFit.contain,
          //       ),
          //     ),
          //   ),
          // ),
          Positioned(
            bottom: clipHeight - (_centerButtonSize * 0.90) + bottomPadding,
            child: GestureDetector(
              onTap: () => onItemTapped(2),
              child: Container(
                width: _centerButtonSize,
                height: _centerButtonSize,
                decoration: const BoxDecoration(
                  color: _purple,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  AppImage.lookitBottomcalender,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// class RPSCustomClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     final double sx = size.width / 360.0;
//     final double sy = size.height / 95.7603;

//     return Path()
//       ..moveTo(113.867 * sx, 15.361 * sy)
//       ..cubicTo(
//         113.867 * sx,
//         15.241 * sy,
//         114.135 * sx,
//         15.2603 * sy,
//         114.403 * sx,
//         15.2603 * sy,
//       )
//       ..cubicTo(
//         114.851 * sx,
//         15.2603 * sy,
//         115.29 * sx,
//         15.3049 * sy,
//         115.717 * sx,
//         15.4387 * sy,
//       )
//       ..cubicTo(
//         131.095 * sx,
//         20.2556 * sy,
//         148.225 * sx,
//         63.2574 * sy,
//         181.52 * sx,
//         60.2574 * sy,
//       )
//       ..cubicTo(
//         215.519 * sx,
//         63.257 * sy,
//         226.106 * sx,
//         18.4099 * sy,
//         243.074 * sx,
//         15.1841 * sy,
//       )
//       ..lineTo(244.259 * sx, 15.0279 * sy)
//       ..cubicTo(
//         244.504 * sx,
//         15.01 * sy,
//         244.751 * sx,
//         14.9996 * sy,
//         245.0 * sx,
//         14.9995 * sy,
//       )
//       ..cubicTo(
//         244.84 * sx,
//         14.9996 * sy,
//         244.665 * sx,
//         14.9995 * sy,
//         244.477 * sx,
//         14.9995 * sy,
//       )
//       ..lineTo(350.954 * sx, 0.95362 * sy)
//       ..cubicTo(
//         355.746 * sx,
//         0.321442 * sy,
//         360.0 * sx,
//         4.05108 * sy,
//         360.0 * sx,
//         8.88491 * sy,
//       )
//       ..lineTo(360.0 * sx, 87.7603 * sy)
//       ..cubicTo(
//         360.0 * sx,
//         92.1786 * sy,
//         356.418 * sx,
//         95.7603 * sy,
//         352.0 * sx,
//         95.7603 * sy,
//       )
//       ..lineTo(8.0 * sx, 95.7603 * sy)
//       ..cubicTo(
//         3.58172 * sx,
//         95.7603 * sy,
//         0.0 * sx,
//         92.1786 * sy,
//         0.0 * sx,
//         87.7603 * sy,
//       )
//       ..lineTo(0.0 * sx, 8.00154 * sy)
//       ..cubicTo(
//         0.0 * sx,
//         3.12721 * sy,
//         4.32189 * sx,
//         -0.61418 * sy,
//         9.14596 * sx,
//         0.08404 * sy,
//       )
//       ..lineTo(113.601 * sx, 15.2025 * sy)
//       ..close();
//   }

//   @override
//   bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
// }

// class RPSCustomClipper extends CustomClipper<Path> {
//   final double screenWidth;

//   const RPSCustomClipper({
//     required this.screenWidth,
//   });

//   @override
//   Path getClip(Size size) {
//     final w = size.width;
//     final h = size.height;

//     double notchFactor;

//     print("width ${w}");
//     print("HEIGHT ${h}");
//     print("HEIGHT ${h * 0.15 }");

//     if (screenWidth < 330) {
//       notchFactor = 0.44;
//     } else if (screenWidth < 340) {
//       notchFactor = 0.42;
//     } else if (screenWidth < 360) {
//       notchFactor = 0.48;
//     } else if (screenWidth < 365) {
//       notchFactor = 0.48;
//     } else if (screenWidth < 375) {
//       notchFactor = 0.62;
//     } else if (screenWidth < 380) {
//       notchFactor = 0.58;
//     } else if (screenWidth < 385) {
//       notchFactor = 0.46;
//     } else if (screenWidth < 390) {
//       notchFactor = 0.46;
//     } else if (screenWidth < 395) {
//       notchFactor = 0.50;
//     } else if (screenWidth < 400) {
//       notchFactor = 0.50;
//     } else if (screenWidth < 405) {
//       notchFactor = 0.50;
//     } else if (screenWidth < 410) {
//       notchFactor = 0.50;
//     } else if (screenWidth < 425) {
//       notchFactor = 0.72;
//     } else {
//       notchFactor = 0.40;
//     }

//     final notchCenter = w / 2;
//     final notchWidth = w * 0.29;

//     final notchStart = notchCenter - notchWidth / 2;
//     final notchEnd = notchCenter + notchWidth / 2;

//     final topSideHeight = h * 0.16;
//     final notchDepth = h * notchFactor;

//     return Path()
//       ..moveTo(10, 0)
//       ..lineTo(notchStart, topSideHeight)
//       ..cubicTo(
//         notchStart + notchWidth * 0.18,
//         topSideHeight,
//         notchStart + notchWidth * 0.28,
//         notchDepth,
//         notchCenter,
//         notchDepth,
//       )
//       ..cubicTo(
//         notchStart + notchWidth * 0.72,
//         notchDepth,
//         notchEnd - notchWidth * 0.18,
//         topSideHeight,
//         notchEnd,
//         topSideHeight,
//       )
//       ..lineTo(w - 10, 0)
//       ..quadraticBezierTo(w, 0, w, 10)
//       ..lineTo(w, h - 8)
//       ..quadraticBezierTo(w, h, w - 8, h)
//       ..lineTo(8, h)
//       ..quadraticBezierTo(0, h, 0, h - 8)
//       ..lineTo(0, 10)
//       ..quadraticBezierTo(0, 0, 10, 0)
//       ..close();
//   }

//   @override
//   bool shouldReclip(covariant RPSCustomClipper oldClipper) {
//     return oldClipper.screenWidth != screenWidth;
//   }
// }

class RPSCustomClipper extends CustomClipper<Path> {
  const RPSCustomClipper();

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;

    print("test ${w}, test ${h}");
    final double notchCenter = w / 2;
    final double notchWidth = (w * 0.29).clamp(90.0, 125.0);
    final double notchStart = notchCenter - (notchWidth / 2);
    final double notchEnd = notchCenter + (notchWidth / 2);
    final double topSideHeight = (h * 0.16).clamp(8.0, 18.0);
    final double notchDepth = (topSideHeight + notchWidth * 0.40).clamp(
      h * 0.42,
      h * 0.75,
    );

    return Path()
      ..moveTo(10, 0)
      ..lineTo(notchStart, topSideHeight)
      ..cubicTo(
        notchStart + notchWidth * 0.18,
        topSideHeight,
        notchStart + notchWidth * 0.28,
        notchDepth,
        notchCenter,
        notchDepth,
      )
      ..cubicTo(
        notchStart + notchWidth * 0.72,
        notchDepth,
        notchEnd - notchWidth * 0.18,
        topSideHeight,
        notchEnd,
        topSideHeight,
      )
      ..lineTo(w - 10, 0)
      ..quadraticBezierTo(w, 0, w, 10)
      ..lineTo(w, h - 8)
      ..quadraticBezierTo(w, h, w - 8, h)
      ..lineTo(8, h)
      ..quadraticBezierTo(0, h, 0, h - 8)
      ..lineTo(0, 10)
      ..quadraticBezierTo(0, 0, 10, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant RPSCustomClipper oldClipper) {
    return false;
  }
}

// class CustomBottomNavBar extends StatelessWidget {
//   final int selectedIndex;
//   final List<_NavItem> navItems;
//   final ValueChanged<int> onItemTapped;
//   final double bottomPadding;

//   static const Color _purple = Color(0xFF9B30D9);
//   static const double _barHeight = 80.0;
//   static const double _centerButtonSize = 56.0;

//   const CustomBottomNavBar({
//     super.key,
//     required this.selectedIndex,
//     required this.navItems,
//     required this.onItemTapped,
//     required this.bottomPadding,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final bottomPadding = MediaQuery.of(context).padding.bottom;

//     return ClipRect(
//       child: SizedBox(
//         height: _barHeight + bottomPadding + 20,
//         child: Stack(
//           clipBehavior: Clip.none,
//           alignment: Alignment.bottomCenter,
//           children: [
//             /// SAFE AREA COLOR ONLY
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: Container(
//                 height: bottomPadding,
//                 color: const Color(0xFF3C096C),
//               ),
//             ),

//             /// CUSTOM BAR
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: CustomPaint(
//                 painter: RPSCustomPainter(),
//                 child: SizedBox(
//                   height: _barHeight + bottomPadding,
//                   width: double.infinity,
//                   child: Padding(
//                     padding: EdgeInsets.only(bottom: bottomPadding),
//                     child: Row(
//                       children: List.generate(navItems.length, (index) {
//                         final item = navItems[index];

//                         if (item.isCenter) {
//                           return Expanded(
//                               child: Align(
//                                   alignment: Alignment.bottomCenter,
//                                   child: Text(
//                                     item.label,
//                                     style: GoogleFonts.inter(
//                                       color: const Color(0xFFc8bfd3),
//                                       fontSize: 10.5,
//                                       fontWeight: FontWeight.w400,
//                                     ),
//                                   )));
//                         }
//                         if (item.isFirst || item.isFifth) {
//                           return Expanded(
//                             child: _NavBarItem(
//                               icon: item.icon,
//                               activeicon: item.activeicon,
//                               label: item.label,
//                               isSelected: selectedIndex == index,
//                               onTap: () => onItemTapped(index),
//                             ),
//                           );
//                         }

//                         if (item.isFourth) {
//                           return Expanded(
//                             child: Padding(
//                               padding: const EdgeInsets.only(top: 15, left: 10),
//                               child: _NavBarItem(
//                                 icon: item.icon,
//                                 activeicon: item.activeicon,
//                                 label: item.label,
//                                 isSelected: selectedIndex == index,
//                                 onTap: () => onItemTapped(index),
//                               ),
//                             ),
//                           );
//                         }
//                         if (item.isSecond) {
//                           return Expanded(
//                             child: Padding(
//                               padding:
//                                   const EdgeInsets.only(top: 15, right: 10),
//                               child: _NavBarItem(
//                                 icon: item.icon,
//                                 activeicon: item.activeicon,
//                                 label: item.label,
//                                 isSelected: selectedIndex == index,
//                                 onTap: () => onItemTapped(index),
//                               ),
//                             ),
//                           );
//                         }

//                         return Expanded(
//                           child: _NavBarItem(
//                             icon: item.icon,
//                             activeicon: item.activeicon,
//                             label: item.label,
//                             isSelected: selectedIndex == index,
//                             onTap: () => onItemTapped(index),
//                           ),
//                         );
//                       }),
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             /// CENTER BUTTON
//             Positioned(
//               bottom: _barHeight - _centerButtonSize / 1 + bottomPadding,
//               child: GestureDetector(
//                 onTap: () => onItemTapped(2),
//                 child: Container(
//                   width: _centerButtonSize,
//                   height: _centerButtonSize,
//                   decoration: BoxDecoration(
//                     color: _purple,
//                     shape: BoxShape.circle,
//                     // border: Border.all(
//                     //   color: Colors.white,
//                     //   width: 3,
//                     // ),
//                     // boxShadow: [
//                     //   BoxShadow(
//                     //     color: _purple.withOpacity(0.5),
//                     //     blurRadius: 12,
//                     //     offset: const Offset(0, 4),
//                     //   ),
//                     // ],
//                   ),
//                   child: Image.asset(
//                     AppImage.lookitBottomcalender,
//                     height: 60,
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class NotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double notchWidth = 90;
    const double notchDepth = 35;

    final double cx = size.width / 2;
    final double left = cx - notchWidth / 2;
    final double right = cx + notchWidth / 2;

    final path = Path();

    /// LEFT SIDE +10 HEIGHT
    path.moveTo(0, 10);

    path.lineTo(left - 28, 10);

    path.cubicTo(left - 10, 10, left - 6, notchDepth, cx, notchDepth);

    path.cubicTo(right + 6, notchDepth, right + 10, 10, right + 28, 10);

    path.lineTo(size.width, 10);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class RPSCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Path path_0 = Path();
    path_0.moveTo(113.867, 15.361);
    path_0.cubicTo(113.867, 15.241, 114.135, 15.2603, 114.403, 15.2603);
    path_0.cubicTo(114.851, 15.2603, 115.29, 15.3049, 115.717, 15.4387);
    path_0.cubicTo(131.095, 20.2556, 148.225, 63.2574, 181.52, 60.2574);
    path_0.cubicTo(215.519, 63.257, 226.106, 18.4099, 243.074, 15.1841);
    path_0.lineTo(244.259, 15.0279);
    path_0.cubicTo(244.504, 15.01, 244.751, 14.9996, 245, 14.9995);
    path_0.cubicTo(244.84, 14.9996, 244.665, 14.9995, 244.477, 14.9995);
    path_0.lineTo(350.954, 0.95362);
    path_0.cubicTo(355.746, 0.321442, 360, 4.05108, 360, 8.88491);
    path_0.lineTo(360, 87.7603);
    path_0.cubicTo(360, 92.1786, 356.418, 95.7603, 352, 95.7603);
    path_0.lineTo(8, 95.7603);
    path_0.cubicTo(3.58172, 95.7603, 0, 92.1786, 0, 87.7603);
    path_0.lineTo(0, 8.00154);
    path_0.cubicTo(0, 3.12721, 4.32189, -0.61418, 9.14596, 0.0840399);
    path_0.lineTo(113.601, 15.2025);
    path_0.close();
    Paint paint_0_fill = Paint()..style = PaintingStyle.fill;
    paint_0_fill.color = Color(0xFF3C096C).withOpacity(1.0);
    canvas.drawPath(path_0, paint_0_fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

class _NavBarItem extends StatelessWidget {
  final String icon;
  final String activeicon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.activeicon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.white24,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: isSelected ? 1.15 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: SvgPicture.asset(
              isSelected ? activeicon : icon,
              height: 26,
              width: 26,
              color: isSelected
                  ? const Color(0xFFC77DFF)
                  : const Color(0xFFc8bfd3),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected
                  ? const Color(0xFFC77DFF)
                  : const Color(0xFFc8bfd3),
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
