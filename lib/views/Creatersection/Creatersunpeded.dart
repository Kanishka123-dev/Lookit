import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AccountSuspendedPage extends StatefulWidget {
  const AccountSuspendedPage({super.key});

  @override
  State<AccountSuspendedPage> createState() => _AccountSuspendedPageState();
}

class _AccountSuspendedPageState extends State<AccountSuspendedPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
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

              // ── Pulsing icon ──────────────────────────────────────
              _SuspendedPulseIcon(controller: _pulseController),
              const SizedBox(height: 24),

              // ── Headline ──────────────────────────────────────────
              Text(
                'Account suspended',
                style: GoogleFonts.inter(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A0533),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Your account has been suspended due to a policy\n'
                'violation. Please contact our support team to resolve this.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF6B7280),
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // ── Details card ──────────────────────────────────────
              const _SuspensionCard(),
              const SizedBox(height: 16),

              // ── Notice box ────────────────────────────────────────
              const _NoticeBox(
                icon: Icons.headset_mic_outlined,
                text:
                    'If you think this is a mistake, please contact our support '
                    'team. We\'ll review your case and get back to you as soon as possible.',
              ),
              const SizedBox(height: 32),

              // ── Actions ───────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: navigate to support / contact page
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3C096C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Contact support',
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
                    // TODO: navigate to policies page
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD1C4E9)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Learn about our policies',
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

// ── Pulsing icon (red theme) ───────────────────────────────────────────────────

class _SuspendedPulseIcon extends StatelessWidget {
  const _SuspendedPulseIcon({required this.controller});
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
                    color: const Color(0xFFE24B4A).withOpacity(opacity),
                  ),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFCEBEB),
                  border: Border.all(
                    color: const Color(0xFFE24B4A),
                    width: 0.5,
                  ),
                ),
                child: const Icon(
                  Icons.block_rounded,
                  color: Color(0xFFA32D2D),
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

// ── Suspension details card ────────────────────────────────────────────────────

class _SuspensionCard extends StatelessWidget {
  const _SuspensionCard();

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
            'SUSPENSION DETAILS',
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.8,
              color: const Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(height: 16),
          const _StepRow(
            status: _StepStatus.flagged,
            title: 'Account flagged',
            subtitle: 'Suspicious activity or policy violation detected',
          ),
          const _StepRow(
            status: _StepStatus.active,
            title: 'Under review by our team',
            subtitle: 'Typically resolved within 24–48 hours',
          ),
          const _StepRow(
            status: _StepStatus.waiting,
            title: 'Account reinstated',
            subtitle: 'Waiting for team decision',
            isLast: true,
          ),
        ],
      ),
    );
  }
}

enum _StepStatus { flagged, active, waiting }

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
      _StepStatus.flagged => const Color(0xFFE24B4A),
      _StepStatus.active => const Color(0xFFEF9F27),
      _StepStatus.waiting => const Color(0xFFD1D5DB),
    };

    final Color titleColor = switch (status) {
      _StepStatus.flagged => const Color(0xFF1A0533),
      _StepStatus.active => const Color(0xFF633806),
      _StepStatus.waiting => const Color(0xFF9CA3AF),
    };

    final Color subtitleColor = switch (status) {
      _StepStatus.flagged => const Color(0xFF6B7280),
      _StepStatus.active => const Color(0xFF854F0B),
      _StepStatus.waiting => const Color(0xFFD1D5DB),
    };

    Widget trailingIcon = const SizedBox(width: 20);
    if (status == _StepStatus.flagged) {
      trailingIcon = const Icon(Icons.error_outline_rounded,
          color: Color(0xFFE24B4A), size: 20);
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

// ── Spinning loader (reused as-is) ─────────────────────────────────────────────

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

// ── Notice box (copied from original, works as-is) ─────────────────────────────

class _NoticeBox extends StatelessWidget {
  const _NoticeBox({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE24B4A), width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFA32D2D), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF791F1F),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
