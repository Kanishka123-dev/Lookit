import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Providers/Authprovider.dart';
import 'package:makkalcalendar/Providers/home_provider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';

class ChannelPendingApprovalPage extends StatefulWidget {
  const ChannelPendingApprovalPage({super.key});

  @override
  State<ChannelPendingApprovalPage> createState() =>
      _ChannelPendingApprovalPageState();
}

class _ChannelPendingApprovalPageState extends State<ChannelPendingApprovalPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    context.read<fetchAuthprovider>().fetchProfile();
    // _refreshUserInfo();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  Future<void> _refreshUserInfo() async {
    final value = await APIServices().getAccessUserInfo();
    if (!mounted) return;

    if (value.code != 200) {
      Vibration.vibrate();
      failedSnackBar(
          context: context, strMessage: 'Failed to refresh user info');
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

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF3C096C), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Pulsing icon ─────────────────────────────────────
              _PulseIcon(controller: _pulseController),
              const SizedBox(height: 24),

              // ── Headline ─────────────────────────────────────────
              Text(
                'Channel created successfully!',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A0533),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Your channel is under review. Our team will verify\n'
                'your details and notify you once its approved.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6B7280),
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // ── Progress card ────────────────────────────────────
              _ProgressCard(),
              const SizedBox(height: 16),

              // ── Notification hint ────────────────────────────────
              _NoticeBox(
                icon: Icons.notifications_outlined,
                text: 'Your channel is under review. Our team will verify\n'
                    'your details and notify you once its approved.',
              ),
              const SizedBox(height: 32),

              // ── Actions ──────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3C096C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Go to home',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    // navigate to review info page
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD1C4E9)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Learn about the review process',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF3C096C),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Pulsing icon ───────────────────────────────────────────────────────────────

class _PulseIcon extends StatelessWidget {
  const _PulseIcon({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final scale = 1.0 + controller.value * 0.35;
        final opacity = (1.0 - controller.value).clamp(0.0, 0.6);
        return SizedBox(
          width: 100,
          height: 100,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.scale(
                scale: scale,
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFEF9F27).withOpacity(opacity),
                  ),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFAEEDA),
                  border: Border.all(
                    color: const Color(0xFFEF9F27),
                    width: 0.5,
                  ),
                ),
                child: const Icon(
                  Icons.access_time_rounded,
                  color: Color(0xFF854F0B),
                  size: 34,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Progress card ──────────────────────────────────────────────────────────────

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE8F5), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'APPROVAL PROGRESS',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
              color: const Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 16),
          const _StepRow(
            status: _StepStatus.done,
            title: 'Channel details submitted',
            subtitle: 'Your profile, bio and category saved',
          ),
          const _StepRow(
            status: _StepStatus.done,
            title: 'Identity verified',
            subtitle: 'Mobile number confirmed',
          ),
          const _StepRow(
            status: _StepStatus.active,
            title: 'Admin review',
            subtitle: 'Typically takes 24–48 hours',
          ),
          const _StepRow(
            status: _StepStatus.waiting,
            title: 'Channel goes live',
            subtitle: 'Waiting for approval',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

enum _StepStatus { done, active, waiting }

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.status,
    required this.title,
    required this.subtitle,
    this.isLast = false,
  });

  final _StepStatus status;
  final String title;
  final String subtitle;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Color dotColor = switch (status) {
      _StepStatus.done => const Color(0xFF639922),
      _StepStatus.active => const Color(0xFFEF9F27),
      _StepStatus.waiting => const Color(0xFFD1D5DB),
    };

    final Color titleColor = switch (status) {
      _StepStatus.active => const Color(0xFF633806),
      _StepStatus.waiting => const Color(0xFF9CA3AF),
      _ => const Color(0xFF1A0533),
    };

    final Color subtitleColor = switch (status) {
      _StepStatus.active => const Color(0xFF854F0B),
      _StepStatus.waiting => const Color(0xFFD1D5DB),
      _ => const Color(0xFF6B7280),
    };

    Widget trailingIcon = const SizedBox(width: 20);
    if (status == _StepStatus.done) {
      trailingIcon = const Icon(Icons.check_circle_rounded,
          color: Color(0xFF639922), size: 20);
    } else if (status == _StepStatus.active) {
      trailingIcon = _SpinningIcon();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              if (!isLast)
                Container(
                  width: 1,
                  height: 36,
                  color: const Color(0xFFE5E7EB),
                  margin: const EdgeInsets.only(top: 4),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: titleColor)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style:
                        GoogleFonts.inter(fontSize: 12, color: subtitleColor)),
              ],
            ),
          ),
          trailingIcon,
        ],
      ),
    );
  }
}

// ── Spinning loader ────────────────────────────────────────────────────────────

class _SpinningIcon extends StatefulWidget {
  @override
  State<_SpinningIcon> createState() => _SpinningIconState();
}

class _SpinningIconState extends State<_SpinningIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _c,
      child:
          const Icon(Icons.refresh_rounded, color: Color(0xFFEF9F27), size: 20),
    );
  }
}

// ── Notice box ─────────────────────────────────────────────────────────────────

class _NoticeBox extends StatelessWidget {
  const _NoticeBox({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAEEDA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFEF9F27), width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF854F0B), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF633806),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
