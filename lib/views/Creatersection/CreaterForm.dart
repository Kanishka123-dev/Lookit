import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/ui/swipebutton.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/views/Creatersection/Createsuccess.dart';
import 'package:pinput/pinput.dart';
import 'package:pinput/pinput.dart' as pinput;
import 'package:wechat_camera_picker/wechat_camera_picker.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

// ─── MAIN FLOW ───────────────────────────────────────────────────────────────
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});
  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  File? croppedImage;
  final ImagePicker _picker = ImagePicker();
  final _nameCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();

  bool _otpSent = false;
  bool _otpVerified = false;
  bool otpisverifyloading = false;
  bool otpsendloading = false;

  void _next() {
    if (_step == 0) {
      if (!_formKey.currentState!.validate()) {
        return;
      } else if (_selectedCategories.isEmpty) {
        vibrate();
        failedSnackBar(
            context: context, strMessage: "Please select the categories");
        return;
      } else if (croppedImage == null || croppedImage == "") {
        vibrate();
        failedSnackBar(context: context, strMessage: "Please Choose the photo");
        return;
      }
      setState(() => _step++);
      return;
    }

    if (_step == 1) {
      if (!_otpSent) {
        _doSendOtp();
      } else if (_otpSent && !_otpVerified) {
        if (_otpController.text.length < 6) {
          setState(() {
            iserror = true;
            errormsg = "Please enter a 6-digit OTP";
          });
        }

        // if () {
        //   failedSnackBar(
        //       context: context, strMessage: "Please enter the 6-digit OTP.");
        // }
      } else if (_otpSent && _otpVerified) {
        setState(() => _step++);
      }
      return;
    }

    if (_step == 2) {
      if (_selectedPosttypes.isEmpty) {
        vibrate();
        failedSnackBar(
            context: context, strMessage: "Please select the Post types");
        return;
      }
      setState(() => _step++);
    }

    if (_step < 3) {
      // setState(() => _step++);
      // if (_step == 1) _startTimer();
    }

    // if (_step < 3) {
    //   setState(() => _step++);
    //   if (_step == 1) {
    //     _otpSent = false; // reset on re-entry
    //     _otpVerified = false;
    //   }
    // }
  }

  // Remove the static const _btnLabels line and replace with:
  String get _currentBtnLabel {
    if (_step == 1) {
      if (_otpVerified) return 'Verified ✓';
      if (otpsendloading) return 'Otp Sending...';
      if (_otpSent) return 'Verify & Continue';
      if (otpisverifyloading && _otpSent) return 'Verifing';
      return 'Send OTP';
    }

    return ['Continue', '', 'Continue', 'Start Creating'][_step];
  }

  final List<CategoryItem> _categories = [
    CategoryItem('All', "assets/images/svg/all.svg"),
    CategoryItem(
      'NEWS',
      "assets/images/svg/news.svg",
    ),
    CategoryItem(
      'Article',
      "assets/images/svg/article2.svg",
    ),
    CategoryItem('Update', "assets/images/svg/update.svg"),
    CategoryItem('Local News', "assets/images/svg/Localnews.svg"),
    CategoryItem('Political', "assets/images/svg/political.svg"),
    CategoryItem('Cinema', "assets/images/svg/cinema.svg"),
    CategoryItem('Meme', "assets/images/svg/meme.svg"),
    CategoryItem('Tech', "assets/images/svg/tech.svg"),
  ];

  // Step 2
  bool _mobileVerified = false;
  bool _isMobileSelected = true;
  bool _emailVerified = false;
  final _otpControllers = List.generate(6, (_) => TextEditingController());
  final _otpFocusNodes = List.generate(6, (_) => FocusNode());
  int _resendSeconds = 45;
  Timer? _timer;
  List<String> _selectedCategories = [];
  List<String> _selectedPosttypes = [];

  // Step 3
  final List<ContentItem> _contentItems = [
    ContentItem(
      title: 'Articles',
      subtitle: 'Long-form stories',
      icon: "assets/images/svg/selectart.svg",
      iconColor: Color(0xFF4A90D9),
    ),
    ContentItem(
        title: 'Posters',
        subtitle: 'Visual graphics',
        icon: "assets/images/svg/Posters.svg",
        iconColor: Color(0xFFD4A017)),
    ContentItem(
        title: 'Breaking News',
        subtitle: 'Reels & updates',
        icon: "assets/images/svg/Videos.svg",
        iconColor: Color(0xFF4CAF50)),
    ContentItem(
        title: 'Polls',
        subtitle: 'Editor picks',
        icon: "assets/images/svg/Videos.svg",
        iconColor: Color(0xFFFF7043)),
    ContentItem(
        title: 'Videos',
        subtitle: 'Exclusive Videos',
        icon: "assets/images/svg/Videos.svg",
        iconColor: Color.fromARGB(255, 117, 12, 215)),
  ];

  // Step 4
  final List<AgreementItem> _agreements = [
    AgreementItem(
      title: 'Community Guidelines',
      subtitle:
          'Respectful, accurate and community-safe content only. No hate speech or misinformation.',
      icon: "assets/images/svg/ShieldTick.svg",
      iconBg: Color(0xFF3D2080),
      iconColor: kWhite,
      checked: true,
    ),
    AgreementItem(
      title: 'Copyright Rules',
      subtitle:
          'Only publish original content. Respect intellectual property and cite sources.',
      icon: "assets/images/svg/atc.svg",
      iconBg: Color(0xFF1B5E20),
      iconColor: kWhite,
      checked: true,
    ),
    AgreementItem(
      title: 'Fake News Warning',
      subtitle:
          'Spreading false information leads to immediate suspension and legal action.',
      icon: "assets/images/svg/Dangerangle.svg",
      iconBg: Color(0xFF7B1A1A),
      iconColor: kWhite,
      checked: true,
    ),
  ];

  final TextEditingController _otpController = TextEditingController();

  void _prev() {
    print(_step);

    if (_step == 1) {
      navigatePop(context);
      return;
    }

    if (_step == 2) {
      _otpSent = false;
      _otpVerified = false;
      otpsendloading = false;
      _otpController.clear();
    }

    setState(() {
      _step--;
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendSeconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSeconds == 0) {
        t.cancel();
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bioCtrl.dispose();
    _otpController.dispose(); // ← add
    for (final c in _otpControllers) c.dispose();
    for (final f in _otpFocusNodes) f.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _doSendOtp() async {
    setState(() => otpsendloading = true);

    try {
      final target = _isMobileSelected
          ? Constants.strMobileNumber
          : Constants.strEmailAddress;

      final bool = APIServices().lookitMobileSendOTP(target);

      if (!mounted) return;

      setState(() {
        otpsendloading = false;
        _otpSent = true;
      });

      _startTimer();
    } catch (e) {
      if (mounted) {
        setState(() => otpsendloading = false); // 🔥 IMPORTANT FIX
        failedSnackBar(
          context: context,
          strMessage: "Failed to send OTP.",
        );
      }
    }
  }

  Future<void> _verifyOtp(String pin) async {
    if (_isMobileSelected) {
      await verifymobileotp();
    } else {
      await verifyemailotp();
    }
  }

  verifyemailotp() async {
    setState(() {
      otpisverifyloading = true;
    });
    APIServices()
        .lookitemailverifySendOTP(
            Constants.strEmailAddress, _otpController.text)
        .then((value) => {
              if (value == true)
                {
                  setState(() {
                    iserror = false;
                    _otpVerified = true;
                    otpisverifyloading = false;
                  }),
                  Future.delayed(const Duration(milliseconds: 600)),
                  setState(() => _step++)
                }
              else
                {
                  setState(() {
                    iserror = true;
                    errormsg = "OTP mismatch or expired, please try again";
                  })
                }
            });
  }

  bool iserror = false;
  String errormsg = "";
  bool _otpVerifyloading = false;

  verifymobileotp() async {
    setState(() {
      _otpVerifyloading = true;
    });
    APIServices()
        .lookitemailverifySendOTP(
            Constants.strMobileNumber, _otpController.text)
        .then((value) => {
              if (value == true)
                {
                  setState(() {
                    _otpVerifyloading = false;
                    iserror = false;
                    _otpVerified = true;
                  }),
                  Future.delayed(const Duration(milliseconds: 600)),
                  _next()
                }
              else
                {
                  setState(() {
                    iserror = true;
                    errormsg = "OTP mismatch or expired, please try again";
                  })
                }
            });
  }

  static const _titles = [
    'Basic Details',
    'Verify Identity',
    'Content Interests',
    'Creator Agreement'
  ];
  static const _subs = [
    'Tell us about yourself',
    'Keep Lookit safe & trusted',
    'What will you create?',
    'What will you create?'
  ];
  static const _stepLabels = ['Details', 'Verify', 'Interests', 'Agree'];

  // Future<void> _submitCreatorProfile() async {
  //   final allAgreed = _agreements.every((a) => a.checked);
  //   if (!allAgreed) {
  //     final unchecked = _agreements.firstWhere((a) => !a.checked);
  //     vibrate();
  //     failedSnackBar(
  //       context: context,
  //       strMessage: 'Please accept "${unchecked.title}" to continue',
  //     );
  //     return;
  //   }

  //   final formData = FormData.fromMap({
  //     "name": _nameCtrl.text,
  //     "bio": _bioCtrl.text,
  //     "categories": _selectedCategories.join(','),
  //     if (croppedImage != null)
  //       "profileimg": await MultipartFile.fromFile(
  //         croppedImage!.path,
  //         filename: croppedImage!.path.split('/').last,
  //       ),
  //   });

  //   APIServices().lookitcreatechannel(formData);
  // }

  Future<void> _submitCreatorProfile() async {
    final allAgreed = _agreements.every((a) => a.checked);

    print(APIConfig.authToken);

    if (!allAgreed) {
      final unchecked = _agreements.firstWhere((a) => !a.checked);
      vibrate();
      failedSnackBar(
        context: context,
        strMessage: 'Please accept "${unchecked.title}" to continue',
      );
      return;
    }

    final isArticle = _selectedPosttypes.contains("Articles") ? "yes" : "no";
    final isposter = _selectedPosttypes.contains("Posters") ? "yes" : "no";
    final isnews = _selectedPosttypes.contains("Breaking News") ? "yes" : "no";
    final ispolls = _selectedPosttypes.contains("Polls") ? "yes" : "no";
    final isvideo = _selectedPosttypes.contains("Videos") ? "yes" : "no";

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${APIConfig.appURL}channel-create'),
      );

      // Headers
      request.headers.addAll({
        'Authorization': "${APIConfig.authToken}",
        'Accept': 'application/json',
      });

      request.fields['channel_name'] = _nameCtrl.text;
      request.fields['name'] = Constants.strUserName;
      request.fields['email'] = Constants.strEmailAddress;
      request.fields['mobile_number'] = Constants.strMobileNumber;
      request.fields['bio'] = _bioCtrl.text;
      request.fields['category'] = _selectedCategories.join(',');
      request.fields['content_articles'] = isArticle;
      request.fields['content_poster'] = isposter;
      request.fields['content_news'] = isnews;
      request.fields['content_poll'] = ispolls;
      request.fields['content_video'] = isvideo;
      request.fields['community_guidelines'] = "yes";
      request.fields['copyright_rules'] = "yes";
      request.fields['fake_news_warning'] = "yes";

      if (croppedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile_image',
            croppedImage!.path,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        navigatePushReplacement(context, ChannelPendingApprovalPage());
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(content: Text('Welcome to Lookit! 🎉')),
        // );
      } else {
        failedSnackBar(
          context: context,
          strMessage: 'Submission failed',
        );
      }
    } catch (e) {
      failedSnackBar(
        context: context,
        strMessage: e.toString(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeStore.isDarkNotifier,
      builder: (context, isDark, child) {
        final bgColor =
            isDark ? const Color(0xFF0B0B0F) : const Color(0xFFFFFFFF);
        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: Column(children: [
              _TopBar(
                  title: _titles[_step],
                  subtitle: _subs[_step],
                  canGoBack: _step > 0,
                  isdarK: isDark,
                  onBack: _prev),
              _ProgressBar(step: _step),
              _StepIndicators(step: _step, labels: _stepLabels, isdarK: isDark),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween<Offset>(
                            begin: const Offset(0.06, 0), end: Offset.zero)
                        .animate(CurvedAnimation(
                            parent: anim, curve: Curves.easeOut)),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: KeyedSubtree(
                      key: ValueKey(_step), child: _buildStep(isDark)),
                ),
              ),
              _GradientButton(
                  label: _currentBtnLabel,
                  otpsendloading: otpsendloading,
                  onTap: _step < 3 ? _next : _submitCreatorProfile),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildStep(bool isDark) {
    switch (_step) {
      case 0:
        return Step1BasicDetails(
          key: const ValueKey('step_1'),
          nameCtrl: _nameCtrl,
          bioCtrl: _bioCtrl,
          formKey: _formKey,
          croppedImage: croppedImage,
          isDark: isDark,
          categories: _categories,
          onCategoriesChanged: (selected) {
            setState(() => _selectedCategories = selected);
          },
          onToggle: (i) {
            setState(() {
              if (i == 0) {
                // All clicked
                final selectAll = !_categories[0].selected;

                for (final c in _categories) {
                  c.selected = selectAll;
                }
              } else {
                // Particular category clicked
                _categories[i].selected = !_categories[i].selected;

                // Check all except index 0
                final allExceptAllSelected =
                    _categories.skip(1).every((c) => c.selected);

                _categories[0].selected = allExceptAllSelected;
              }

              // Store selected categories without "All"
              _selectedCategories = _categories
                  .skip(1)
                  .where((c) => c.selected)
                  .map((c) => c.name)
                  .toList();
            });

            print(_selectedCategories);
          },
          updateImage: (file) {
            setState(() {
              croppedImage = file;
            });
          },
        );
      case 1:
        return Step2Verify(
          key: const ValueKey('step_2'),
          isDark: isDark,
          mobileVerified: _isMobileSelected,
          emailVerified: !_isMobileSelected,
          iserror: iserror,
          error: errormsg,
          onToggleMobile: () {
            if (!_isMobileSelected) {
              setState(() {
                _isMobileSelected = true;
                _otpSent =
                    false; // reset so user sends OTP again for new method
                _otpVerified = false;
                _otpController.clear();
              });
            }
          },
          onToggleEmail: () {
            if (_isMobileSelected) {
              setState(() {
                _isMobileSelected = false;
                _otpSent = false;
                _otpVerified = false;
                _otpController.clear();
              });
            }
          },
          otpSent: _otpSent,
          otpController: _otpController,
          resendSeconds: _resendSeconds,
          onResend: () {
            _startTimer();
            _doSendOtp();
          },
          onPinCompleted: _verifyOtp,
        );
      case 2:
        return Step3ContentInterests(
          key: const ValueKey('step_3'),
          isDark: isDark,
          categories: _contentItems,
          onCategoriesChanged: (selected) {
            setState(() => _selectedPosttypes = selected);
            print('Selected: $_selectedPosttypes');
          },
          onToggle: (i) {
            setState(() {
              // toggle selection
              _contentItems[i].selected = !_contentItems[i].selected;

              // rebuild selected titles list immediately after toggle
              _selectedPosttypes = _contentItems
                  .where((c) => c.selected)
                  .map((c) => c.title)
                  .toList();
            });
            print('Selected post types: $_selectedPosttypes');
          },
        );
      case 3:
        return Step4CreatorAgreement(
          isDark: isDark,
          key: const ValueKey('step_4'),
          items: _agreements,
          onToggle: (i) =>
              setState(() => _agreements[i].checked = !_agreements[i].checked),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

TextStyle textstyle({
  required bool isDark,
}) {
  return GoogleFonts.dmSans(
    color: isDark ? Colors.white : Colors.black,
    fontSize: 14,
  );
}

// ─── INPUT DECORATION ────────────────────────────────────────────────────────
InputDecoration commonInputDecoration({
  required String hintText,
  required bool isDark,
  Widget? prefixIcon,
}) {
  return InputDecoration(
    hintText: hintText,
    prefixIcon: prefixIcon,
    iconColor: isDark ? Color(0XFF7E7E8F) : const Color(0xFF555555),
    hintStyle: GoogleFonts.dmSans(
        fontSize: 15,
        color: isDark ? Color(0XFF7E7E8F) : const Color(0xFF555555)),
    filled: true,
    fillColor: isDark ? const Color(0xFF0B0B0F) : Colors.white,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
          color: isDark ? Color(0XFF232330) : const Color(0xFFEAEAEA)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kPurple, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Colors.red, width: 1.5),
    ),
  );
}

// ─── SHARED WIDGETS ──────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final String title, subtitle;
  final bool canGoBack;
  final bool isdarK;
  final VoidCallback onBack;
  const _TopBar(
      {required this.title,
      required this.subtitle,
      required this.canGoBack,
      required this.isdarK,
      required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            GestureDetector(
              onTap: canGoBack ? onBack : null,
              child: Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                    border: Border.all(
                        width: 2,
                        color: isdarK ? Color(0xFF232330) : Color(0xFFEAEAEA)),
                    color: isdarK ? Color(0xFF0B0B0F) : Color(0xFFF6F6F6),
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.chevron_left,
                    color: canGoBack ? kTextDark : kTextMuted, size: 24),
              ),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isdarK
                          ? Color(0XFFFFFFFF)
                          : const Color(0xFF1B1B1B))),
              Text(subtitle,
                  style: GoogleFonts.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      color: isdarK
                          ? Color(0XFF7E7E8F)
                          : const Color(0xFF555555))),
            ]),
          ]),
          SunMoonToggle(isDark: ThemeStore.isDark, onToggle: ThemeStore.toggle),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int step;
  const _ProgressBar({required this.step});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: Stack(children: [
          Container(height: 4, color: const Color(0xFFE0DCF5)),
          AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            widthFactor: (step + 1) / 4,
            child: Container(
                height: 4,
                decoration: const BoxDecoration(gradient: kGradient)),
          ),
        ]),
      ),
    );
  }
}

class _StepIndicators extends StatelessWidget {
  final int step;
  final bool isdarK;
  final List<String> labels;
  const _StepIndicators({
    required this.step,
    required this.labels,
    required this.isdarK,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(4, (i) {
          final isActive = i == step;
          final isDone = i < step;
          return Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: (isActive || isDone) ? kGradient : null,
                color: (!isActive && !isDone)
                    ? isdarK
                        ? Color(0xFF0B0B0F)
                        : Color(0xFFF6F6F6)
                    : null,
                border: Border.all(
                    color: (isActive || isDone)
                        ? Colors.transparent
                        : isdarK
                            ? Color(0xFF232330)
                            : Color(0xFFEAEAEA),
                    width: 1.5),
              ),
              padding: EdgeInsets.all(2),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? Colors.black
                        : isDone
                            ? null
                            : Colors.transparent,
                    gradient: isDone ? kGradient : null),
                child: Center(
                  child: isDone
                      ? const Icon(Icons.check, size: 16, color: kWhite)
                      : Text('${i + 1}',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isActive ? kWhite : kTextMuted)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(labels[i],
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                    color: isActive ? kPurple : kTextMuted)),
          ]);
        }),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool otpsendloading;
  const _GradientButton(
      {required this.label, required this.onTap, required this.otpsendloading});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
              gradient: kGradient, borderRadius: BorderRadius.circular(16)),
          child: Center(
              child: otpsendloading
                  ? CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : Text(label,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kWhite,
                          letterSpacing: 0.3))),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STEP 1 — BASIC DETAILS
// ─────────────────────────────────────────────────────────────────────────────
class Step1BasicDetails extends StatefulWidget {
  final TextEditingController nameCtrl, bioCtrl;
  final GlobalKey<FormState> formKey;
  final File? croppedImage;
  final ValueChanged<File> updateImage;
  final bool isDark;
  final List<CategoryItem> categories;
  final void Function(int) onToggle;
  final ValueChanged<List<String>> onCategoriesChanged;

  const Step1BasicDetails({
    super.key,
    required this.nameCtrl,
    required this.bioCtrl,
    required this.formKey,
    required this.croppedImage,
    required this.updateImage,
    required this.isDark,
    required this.categories,
    required this.onCategoriesChanged,
    required this.onToggle,
  });

  @override
  State<Step1BasicDetails> createState() => _Step1BasicDetailsState();
}

class _Step1BasicDetailsState extends State<Step1BasicDetails> {
  File? croppedimage;

  @override
  void initState() {
    super.initState();
    croppedimage = widget.croppedImage;
  }

  Future<void> _pickImage(ImageSource source) async {
    final image = await _picker.pickImage(source: source, imageQuality: 80);
    if (image == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: "Crop Image"),
      ],
    );

    if (cropped != null) {
      final file = File(cropped.path);

      setState(() {
        croppedimage = file;
      });

      widget.updateImage(file);
    }
  }

  Future<void> _pickFromGallery() async {
    final List<AssetEntity>? assets = await AssetPicker.pickAssets(
      context,
      pickerConfig: const AssetPickerConfig(
        maxAssets: 1,
        requestType: RequestType.image,
      ),
    );
    if (assets != null && assets.isNotEmpty) {
      final file = await assets.first.file;
      if (file != null) _cropAndUpdate(file);
    }
  }

  Future<void> _pickFromCamera() async {
    final AssetEntity? entity = await CameraPicker.pickFromCamera(
      context,
      pickerConfig: const CameraPickerConfig(
        enableRecording: false,
        textDelegate: const EnglishCameraPickerTextDelegate(),
      ),
    );
    if (entity != null) {
      final file = await entity.file;
      if (file != null) _cropAndUpdate(file);
    }
  }

  Future<void> _cropAndUpdate(File file) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: file.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: false,
        ),
        IOSUiSettings(title: "Crop Image"),
      ],
    );
    if (cropped != null) {
      final result = File(cropped.path);
      setState(() => croppedimage = result);
      widget.updateImage(result);
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              color: widget.isDark
                  ? Colors.white.withOpacity(0.07)
                  : Colors.white.withOpacity(0.45),
              border: Border(
                top: BorderSide(
                  color: widget.isDark
                      ? Colors.white.withOpacity(0.12)
                      : Colors.white.withOpacity(0.7),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 25),
                  // Drag handle
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: widget.isDark
                          ? Colors.white.withOpacity(0.2)
                          : Colors.black.withOpacity(0.15),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _GlassSheetTile(
                    icon: Icons.camera_alt_outlined,
                    label: 'Camera',
                    isDark: widget.isDark,
                    onTap: () {
                      Navigator.pop(context);
                      // _pickFromCamera();
                      _pickImage(ImageSource.camera);
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Divider(
                      height: 1,
                      thickness: 0.5,
                      color: widget.isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.08),
                    ),
                  ),
                  _GlassSheetTile(
                    icon: Icons.photo_library_outlined,
                    label: 'Gallery',
                    isDark: widget.isDark,
                    onTap: () {
                      Navigator.pop(context);
                      // _pickFromGallery();
                      _pickImage(ImageSource.gallery);
                    },
                  ),
                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        children: [
          Form(
            key: widget.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile photo
                Row(children: [
                  Center(
                    child: GestureDetector(
                      onTap: _showImageSourceSheet,
                      child: Row(
                        children: [
                          ClipRRect(
                            child: widget.croppedImage == null
                                ? DottedBorder(
                                    options: RoundedRectDottedBorderOptions(
                                      radius: Radius.circular(12),
                                      color: widget.isDark
                                          ? Color(0XFF232330)
                                          : const Color(
                                              0xFFEAEAEA), // Border color
                                      strokeWidth: 3, // Border thickness
                                      dashPattern: [
                                        3,
                                        5
                                      ], // 8px dash, 4px gap = dashed effect
                                    ),

                                    //   borderType: BorderType.RRect,
                                    //   radius: Radius.circular(5),
                                    child: Container(
                                      height: 80,
                                      width: 80,
                                      child: Icon(
                                        Icons.camera_alt_outlined,
                                        size: 34,
                                        color: AppColor.colorPrimary,
                                      ),
                                    ))
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.file(
                                        height: 80,
                                        width: 80,
                                        widget.croppedImage!),
                                  ),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Profile Photo',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: widget.isDark
                                            ? Color(0XFFFFFFFF)
                                            : const Color(0xFF1B1B1B))),
                                Text('Tap to upload',
                                    style: GoogleFonts.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                        color: widget.isDark
                                            ? Color(0XFF7E7E8F)
                                            : const Color(0xFF555555))),
                              ])
                        ],
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                _FieldLabel('Channel Name', widget.isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: widget.nameCtrl,
                  maxLength: 15,
                  cursorColor: widget.isDark ? Colors.white : kPurple,
                  style: TextStyle(
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your Channel name';
                    }
                    return null;
                  },
                  buildCounter: (
                    context, {
                    required int currentLength,
                    required bool isFocused,
                    required int? maxLength,
                  }) {
                    return Text(
                      '$currentLength/$maxLength',
                      style: GoogleFonts.dmSans(
                        fontSize: 8,
                        color: widget.isDark ? Colors.white70 : Colors.black,
                      ),
                    );
                  },
                  decoration: commonInputDecoration(
                    hintText: 'Enter your Channel name',
                    isDark: widget.isDark,
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: widget.isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),

                // SizedBox(height: 5),
                _FieldLabel('Bio', widget.isDark),
                const SizedBox(height: 6),
                TextFormField(
                  controller: widget.bioCtrl,
                  maxLines: 4,
                  maxLength: 250,
                  style: TextStyle(
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontSize: 16,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter your bio';
                    }
                    return null;
                  },
                  buildCounter: (
                    context, {
                    required int currentLength,
                    required bool isFocused,
                    required int? maxLength,
                  }) {
                    return Text(
                      '$currentLength/$maxLength',
                      style: GoogleFonts.dmSans(
                        fontSize: 8,
                        color: widget.isDark ? Colors.white70 : Colors.black,
                      ),
                    );
                  },
                  decoration: commonInputDecoration(
                    hintText: 'Write a short bio...',
                    isDark: widget.isDark,
                    prefixIcon: Icon(
                      Icons.edit,
                      color: widget.isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _FieldLabel('Choose Your Category', widget.isDark),
                const SizedBox(height: 10),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95),
            itemBuilder: (ctx, i) {
              final cat = widget.categories[i];
              return GestureDetector(
                onTap: () {
                  widget.onToggle(i);

                  // collect selected after toggle
                  final selected = widget.categories
                      .where((c) => c.selected)
                      .map((c) => c.name)
                      .toList();

                  widget.onCategoriesChanged(selected);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: widget.isDark
                        ? const Color(0xFF0B0B0F) // dark selected bg
                        : const Color(0xFFF6F6F6), // light selected bg
                    // light unselected bg
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: widget.isDark
                          ? const Color(0xFF232330)
                          : const Color(0xFFEAEAEA),
                      width: 1.5,
                    ),
                  ),
                  child: Stack(children: [
                    Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        ShaderMask(
                          shaderCallback: (bounds) => (cat.selected
                                  ? kGradient
                                  : LinearGradient(
                                      colors: [
                                        widget.isDark
                                            ? Colors.white54
                                            : Colors.black38,
                                        widget.isDark
                                            ? Colors.white54
                                            : Colors.black38,
                                      ],
                                    ))
                              .createShader(bounds),
                          child: SvgPicture.asset(cat.icon),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: cat.selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: cat.selected
                                ? kPurple
                                : (widget.isDark ? Colors.white70 : kTextDark),
                          ),
                        ),
                      ]),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: cat.selected ? kGradient : null,
                          color: cat.selected ? null : Colors.transparent,
                          border: Border.all(
                            color: cat.selected
                                ? Colors.transparent
                                : (widget.isDark
                                    ? Colors.white24
                                    : const Color(0xFFCCC8DC)),
                            width: 1.5,
                          ),
                        ),
                        child: cat.selected
                            ? const Icon(Icons.check, size: 12, color: kWhite)
                            : null,
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class Step2Verify extends StatefulWidget {
  final bool mobileVerified;
  final bool emailVerified;
  final String error;
  final bool iserror;
  final bool isDark;
  final VoidCallback onToggleMobile;
  final VoidCallback onToggleEmail;
  final int resendSeconds;
  final VoidCallback onResend;
  final bool otpSent; // ← new
  final TextEditingController otpController; // ← passed from parent
  final void Function(String pin) onPinCompleted;

  const Step2Verify({
    super.key,
    required this.mobileVerified,
    required this.emailVerified,
    required this.error,
    required this.iserror,
    required this.onToggleMobile,
    required this.onToggleEmail,
    required this.resendSeconds,
    required this.onResend,
    required this.otpSent,
    required this.isDark,
    required this.otpController,
    required this.onPinCompleted,
  });

  @override
  State<Step2Verify> createState() => _Step2VerifyState();
}

class _Step2VerifyState extends State<Step2Verify> with CodeAutoFill {
  @override
  void initState() {
    super.initState();
    if (widget.otpSent) SmsAutoFill().listenForCode();
  }

  @override
  void didUpdateWidget(Step2Verify oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Start listening once OTP is sent
    if (!oldWidget.otpSent && widget.otpSent) {
      SmsAutoFill().listenForCode();
    }
  }

  @override
  void codeUpdated() {
    if (code != null && code!.length == 6) {
      widget.otpController.text = code!;
      widget.onPinCompleted(code!);
    }
  }

  @override
  void dispose() {
    cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool canResend = widget.resendSeconds == 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        // mainAxisSize: MainAxisSize.min,
        children: [
          _VerifyMethodTile(
            icon: Icons.phone_outlined,
            title: 'Mobile OTP',
            subtitle: 'Verify via ${Constants.strMobileNumber}',
            isdark: widget.isDark,
            selected: widget.mobileVerified,
            onTap: widget.onToggleMobile,
          ),
          const SizedBox(height: 12),
          if (Constants.strEmailAddress != null &&
              Constants.strEmailAddress.isNotEmpty)
            _VerifyMethodTile(
              icon: Icons.mail_outline,
              title: 'Email Verification',
              subtitle: Constants.strEmailAddress,
              isdark: widget.isDark,
              selected: widget.emailVerified,
              onTap: widget.onToggleEmail,
            ),
          if (Constants.strEmailAddress == "" &&
              Constants.strEmailAddress.isEmpty)
            _VerifyMethodTile(
              icon: Icons.mail_outline,
              title: 'Email Verification',
              subtitle: "----",
              isdark: widget.isDark,
              selected: widget.emailVerified,
              onTap: () {},
            ),
          const SizedBox(height: 28),
          const Text(
            'Enter the OTP sent to your number',
            style: TextStyle(fontSize: 14, color: kTextMuted),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Align(
              alignment: Alignment.center,
              child: Pinput(
                length: 6,
                controller: widget.otpController,
                onCompleted: widget.onPinCompleted,
                errorText: 'Please enter correct OTP',
                defaultPinTheme: pinput.PinTheme(
                  width: 40,
                  height: 50,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kPurple,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: widget.isDark
                            ? Color(0XFF232330)
                            : const Color(0xFFEAEAEA)),
                  ),
                ),
                focusedPinTheme: pinput.PinTheme(
                  width: 44,
                  height: 54,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: kPurple,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: kPurple, width: 2),
                  ),
                ),
              ),
            ),
          ),
          widget.iserror
              ? Align(
                  alignment: Alignment.center,
                  child: Text(
                    widget.error,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.red,
                    ),
                  ),
                )
              : SizedBox.shrink(),
          const SizedBox(height: 22),
          if (widget.otpSent) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  canResend
                      ? "Didn't receive the code?"
                      : "Didn't receive? Resend in ${widget.resendSeconds}s",
                  style: const TextStyle(fontSize: 13, color: kTextMuted),
                ),
                GestureDetector(
                  onTap: canResend ? widget.onResend : null,
                  child: Text(
                    'Resend',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: canResend ? kPurple : kTextMuted,
                    ),
                  ),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }
}

class _VerifyMethodTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool selected;
  final bool isdark;
  final VoidCallback onTap;
  const _VerifyMethodTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.isdark,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isdark
              ? selected
                  ? kPurple.withOpacity(0.2)
                  : Color(0xFF0B0B0F)
              : selected
                  ? kPurple.withOpacity(0.5)
                  : Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: isdark
                  ? selected
                      ? kPurple
                      : Color(0xFF232330)
                  : Color(0xFFEAEAEA),
              width: 1.5),
        ),
        child: Row(children: [
          Icon(icon,
              color: isdark
                  ? selected
                      ? kPurple
                      : Color(0xFFBCBCBC)
                  : kTextMuted,
              size: 22),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color:
                            !isdark ? Color(0xFF0B0B0F) : Color(0xFFEAEAEA))),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color:
                            !isdark ? Color(0xFF555555) : Color(0xFF7E7E8F))),
              ])),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: selected
                  ? null
                  : Border.all(
                      width: 1,
                      color: isdark ? Color(0xFF232330) : Color(0xFFEAEAEA)),
              gradient: selected ? kGradient : null,
              color: selected
                  ? null
                  : isdark
                      ? Color(0xFF0B0B0F)
                      : Color(0xFFFFFFFF),
            ),
            child: selected
                ? const Icon(Icons.check, size: 16, color: kWhite)
                : null,
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STEP 3 — CONTENT INTERESTS
// ─────────────────────────────────────────────────────────────────────────────
class Step3ContentInterests extends StatefulWidget {
  final bool isDark;
  final List<ContentItem> categories;
  final void Function(int) onToggle;
  final ValueChanged<List<String>> onCategoriesChanged;

  const Step3ContentInterests({
    super.key,
    required this.isDark,
    required this.categories,
    required this.onCategoriesChanged,
    required this.onToggle,
  });

  @override
  State<Step3ContentInterests> createState() => _Step3ContentInterestsState();
}

class _Step3ContentInterestsState extends State<Step3ContentInterests> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.8,
        ),
        itemBuilder: (ctx, i) {
          final cat = widget.categories[i];
          return GestureDetector(
            onTap: () {
              widget.onToggle(i);
              final selected = widget.categories
                  .where((c) => c.selected)
                  .map((c) => c.title)
                  .toList();
              widget.onCategoriesChanged(selected);
            },
            child: AnimatedContainer(
              padding: EdgeInsets.all(10.0),
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? const Color(0xFF0B0B0F)
                    : const Color(0xFFF6F6F6),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: widget.isDark
                      ? const Color(0xFF232330)
                      : const Color(0xFFEAEAEA),
                  width: cat.selected ? 1.5 : 1,
                ),
              ),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          cat.icon,
                          width: 20,
                          height: 20,
                          color: cat.iconColor,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          cat.title,
                          textAlign: TextAlign.left,
                          style: GoogleFonts.dmSans(
                            fontSize: 12,
                            fontWeight: cat.selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: widget.isDark ? Colors.white70 : kTextDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat.subtitle,
                          textAlign: TextAlign.left,
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            fontWeight: cat.selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: widget.isDark ? Colors.white70 : kTextDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: cat.selected ? kGradient : null,
                        color: cat.selected
                            ? null
                            : widget.isDark
                                ? null
                                : Colors.white,
                        border: Border.all(
                          color: cat.selected
                              ? Colors.transparent
                              : widget.isDark
                                  ? Colors.white24
                                  : const Color(0xFFCCC8DC),
                          width: 1.5,
                        ),
                      ),
                      child: cat.selected
                          ? const Icon(Icons.check, size: 12, color: kWhite)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class Step4CreatorAgreement extends StatefulWidget {
  final List<AgreementItem> items;
  final bool isDark;
  final void Function(int) onToggle;
  const Step4CreatorAgreement(
      {super.key,
      required this.isDark,
      required this.items,
      required this.onToggle});

  @override
  State<Step4CreatorAgreement> createState() => _Step4CreatorAgreementState();
}

class _Step4CreatorAgreementState extends State<Step4CreatorAgreement> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Container(
        decoration: BoxDecoration(
            border: Border.all(
                color: widget.isDark ? Color(0xFF232330) : Color(0xFFEAEAEA)),
            color: widget.isDark ? Color(0xFF0B0B0F) : Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: List.generate(widget.items.length, (i) {
            final item = widget.items[i];
            final isLast = i == widget.items.length - 1;
            return GestureDetector(
              onTap: () => widget.onToggle(i),
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                              color: item.iconBg,
                              borderRadius: BorderRadius.circular(14)),
                          child: SvgPicture.asset(
                            item.icon,
                            width: 10,
                            height: 10,
                            color: item.iconColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(item.title,
                                  style: GoogleFonts.dmSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: kTextDark)),
                              const SizedBox(height: 4),
                              Text(item.subtitle,
                                  style: GoogleFonts.dmSans(
                                      fontSize: 13,
                                      color: kTextMuted,
                                      height: 1.45)),
                            ])),
                        const SizedBox(width: 12),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: item.checked ? kGradient : null,
                            color:
                                item.checked ? null : const Color(0xFFE8E4F0),
                          ),
                          child: item.checked
                              ? const Icon(Icons.check, size: 16, color: kWhite)
                              : const Icon(Icons.check,
                                  size: 16, color: kWhite),
                        ),
                      ]),
                ),
                if (!isLast)
                  Divider(
                      height: 1,
                      thickness: 0.8,
                      color: widget.isDark
                          ? Color(0xFF232330)
                          : Color(0xFFEAEAEA)),
              ]),
            );
          }),
        ),
      ),
    );
  }
}

// ─── SHARED HELPERS ──────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String text;
  final bool isDark;

  _FieldLabel(this.text, this.isDark);
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: isDark ? Color(0xFFCBD5E1) : Color(0xFF888888)));
}

class _WhiteField extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final double height;
  const _WhiteField(
      {required this.child, required this.isDark, required this.height});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration:
          BoxDecoration(color: kWhite, borderRadius: BorderRadius.circular(14)),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
  }
}

class _GlassSheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _GlassSheetTile({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFF7B2FBE), Color(0xFFCC00CC)],
              ).createShader(bounds),
              child: Icon(icon, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? Colors.white.withOpacity(0.85)
                    : Colors.black.withOpacity(0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const kPurple = Color(0xFF7B2FBE);
const kMagenta = Color(0xFFCC00CC);
const kBg = Color(0xFFF0EDE8);
const kWhite = Colors.white;
const kTextDark = Color(0xFF1A1A2E);
const kTextMuted = Color(0xFF9A93B8);
const kBorderLight = Color(0xFFD0C8F0);
const kPurpleBg = Color(0xFFF0EAFA);

const kGradient =
    LinearGradient(colors: [Color(0xFF7B2FBE), Color(0xFFCC00CC)]);

// ─── MODELS ──────────────────────────────────────────────────────────────────
class CategoryItem {
  final String name;
  final String icon;
  bool selected;
  CategoryItem(this.name, this.icon, {this.selected = false});
}

class ContentItem {
  final String title, subtitle;
  final String icon;
  final Color iconColor;
  bool selected;
  ContentItem(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.iconColor,
      this.selected = false});
}

class AgreementItem {
  final String title, subtitle;
  final String icon;
  final Color iconBg, iconColor;
  bool checked;
  AgreementItem(
      {required this.title,
      required this.subtitle,
      required this.icon,
      required this.iconBg,
      required this.iconColor,
      this.checked = false});
}
