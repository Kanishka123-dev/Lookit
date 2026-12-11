import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/Monetization/WithdrawalPage.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';

enum _PayoutType { bank, upi }

class CashWithdrawalPage extends StatefulWidget {
  final int availableCredits;
  final int reservedCredits;

  const CashWithdrawalPage({
    super.key,
    required this.availableCredits,
    required this.reservedCredits,
  });

  @override
  State<CashWithdrawalPage> createState() => _CashWithdrawalPageState();
}

class _CashWithdrawalPageState extends State<CashWithdrawalPage> {
  // Same colors as LookitPremiumPage.
  static const Color _headingPlum = Color(0xFF5B1568);
  static const Color _cardLavender = Color(0xFFD6C3DE);
  static const Color _dividerLavender = Color(0xFFC3A9CE);
  static const Color _deepPlum = Color(0xFF3A0442);
  static const Color _selectionPurple = Color(0xFF720A84);
  static const Color _green = Color(0xFF2EBD4E);

  static const LinearGradient _purpleGradient = LinearGradient(
    colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );

  int _step = 0;
  _PayoutType _payoutType = _PayoutType.bank;

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _aadhaarController = TextEditingController();

  final TextEditingController _accountHolderController =
      TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _upiIdController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _dobController.dispose();
    _aadhaarController.dispose();
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    _ifscController.dispose();
    _upiIdController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _selectionPurple,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _verifyIdentity() {
    if (_fullNameController.text.trim().isEmpty ||
        _dobController.text.trim().isEmpty ||
        _aadhaarController.text.trim().isEmpty) {
      _showMessage('Please fill in all the fields to continue.');
      return;
    }

    // Connect your identity verification API here.
    setState(() => _step = 1);
  }

  void _verifyPayoutAccount() {
    final bool missing = _payoutType == _PayoutType.bank
        ? _accountHolderController.text.trim().isEmpty ||
              _accountNumberController.text.trim().isEmpty ||
              _ifscController.text.trim().isEmpty
        : _accountHolderController.text.trim().isEmpty ||
              _upiIdController.text.trim().isEmpty;

    if (missing) {
      _showMessage('Please fill in all the payout details.');
      return;
    }

    // Connect your bank/UPI verification API here.
    setState(() => _step = 2);
  }

  // void _activateMonetization() {
  //   // Connect your monetization activation API here.
  //   _showMessage('Connect your activation API to continue.');
  // }

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _selectionPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _dobController.text =
          '${picked.day.toString().padLeft(2, '0')}-'
          '${picked.month.toString().padLeft(2, '0')}-'
          '${picked.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),

                  const SizedBox(height: 18),

                  _buildTitleCard(),

                  const SizedBox(height: 20),

                  _buildStepIndicator(),

                  const SizedBox(height: 20),

                  if (_step == 0) ..._buildCreatorIdentityStep(),
                  if (_step == 1) ..._buildPayoutAccountStep(),
                  if (_step == 2) ..._buildReviewStep(),

                  const SizedBox(height: 24),

                  Center(
                    child: Text(
                      'Lookit monetization policy 0.1',
                      style: GoogleFonts.dmSans(
                        color: Colors.black45,
                        fontSize: 11,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Header styled like LookitPremiumPage.
  Widget _buildHeader() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: const Icon(Icons.arrow_back, size: 20, color: Colors.black),
        ),
        const SizedBox(width: 5),
        Text(
          'Cash Withdrawal',
          style: GoogleFonts.dmSans(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Main banner uses the same gradient and compact dimensions.
  Widget _buildTitleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
      decoration: BoxDecoration(
        gradient: _purpleGradient,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Set up monetization',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Complete your identity and payout verification '
            'to prepare your account for monetization.',
            style: GoogleFonts.dmSans(
              color: const Color(0xFFD6BFD9),
              fontSize: 11,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF9A2CAF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: Colors.white,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _step == 0
                        ? 'Step 1 of 3 · Creator Identity'
                        : _step == 1
                        ? 'Step 2 of 3 · Payout Account'
                        : 'Step 3 of 3 · Review & Activate',
                    style: GoogleFonts.dmSans(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${((_step + 1) * 100 / 3).round()}%',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Compact progress indicator.
  Widget _buildStepIndicator() {
    const labels = ['Identity', 'Payout', 'Activate'];

    return Row(
      children: List.generate(3, (index) {
        final bool completed = index < _step;
        final bool current = index == _step;
        final bool active = index <= _step;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 27,
                      height: 27,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: completed
                            ? _green
                            : current
                            ? _headingPlum
                            : _cardLavender,
                        border: Border.all(
                          color: active ? _headingPlum : _dividerLavender,
                        ),
                      ),
                      child: Icon(
                        completed ? Icons.check : Icons.circle,
                        size: completed ? 15 : 9,
                        color: active ? Colors.white : _headingPlum,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[index],
                      style: GoogleFonts.dmSans(
                        color: active ? _headingPlum : Colors.black45,
                        fontSize: 10,
                        fontWeight: current ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (index != 2)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 19),
                    height: 2,
                    color: index < _step ? _green : _dividerLavender,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  // STEP 1: Creator Identity.
  List<Widget> _buildCreatorIdentityStep() {
    return [
      _buildStepCard(
        icon: Icons.person_outline,
        title: 'Creator Identity',
        subtitle: 'Verify your personal information',
        child: Column(
          children: [
            const SizedBox(height: 15),

            _buildTextField(
              controller: _fullNameController,
              hint: 'Full Name',
              prefixIcon: Icons.person_outline,
            ),

            const SizedBox(height: 10),

            _buildTextField(
              controller: _dobController,
              hint: 'Date of birth',
              prefixIcon: Icons.calendar_today_outlined,
              readOnly: true,
              onTap: _selectDateOfBirth,
            ),

            const SizedBox(height: 10),

            _buildTextField(
              controller: _aadhaarController,
              hint: 'Aadhaar Number',
              prefixIcon: Icons.badge_outlined,
              keyboardType: TextInputType.number,
              maxLength: 12,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),

            const SizedBox(height: 16),

            _buildGradientButton(
              label: 'Verify Identity',
              icon: Icons.arrow_forward_rounded,
              onTap: _verifyIdentity,
            ),
          ],
        ),
      ),

      const SizedBox(height: 16),

      _buildLockedStepPreview(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Payout Account',
        subtitle: 'Choose where you want to receive earnings',
      ),
    ];
  }

  // STEP 2: Payout Account.
  List<Widget> _buildPayoutAccountStep() {
    return [
      _buildStepCard(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Payout Account',
        subtitle: 'Choose where you want to receive earnings',
        child: Column(
          children: [
            const SizedBox(height: 15),

            _buildPayoutTypeOption(
              type: _PayoutType.bank,
              icon: Icons.account_balance_outlined,
              title: 'Bank Account',
              description: 'Receive earnings directly into your bank',
            ),

            const SizedBox(height: 10),

            _buildPayoutTypeOption(
              type: _PayoutType.upi,
              icon: Icons.qr_code_scanner_outlined,
              title: 'UPI',
              description: 'Receive earnings through UPI',
            ),

            const SizedBox(height: 15),

            _buildTextField(
              controller: _accountHolderController,
              hint: 'Account Holder Name',
              prefixIcon: Icons.person_outline,
            ),

            const SizedBox(height: 10),

            if (_payoutType == _PayoutType.bank) ...[
              _buildTextField(
                controller: _accountNumberController,
                hint: 'Account Number',
                prefixIcon: Icons.numbers_rounded,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),

              const SizedBox(height: 10),

              _buildTextField(
                controller: _ifscController,
                hint: 'IFSC Code',
                prefixIcon: Icons.account_balance_outlined,
                textCapitalization: TextCapitalization.characters,
              ),
            ] else ...[
              _buildTextField(
                controller: _upiIdController,
                hint: 'UPI ID',
                prefixIcon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
            ],

            const SizedBox(height: 16),

            _buildGradientButton(
              label: 'Verify Payout Account',
              icon: Icons.verified_outlined,
              onTap: _verifyPayoutAccount,
            ),

            const SizedBox(height: 8),

            _buildBackButton(
              label: 'Back to Identity',
              onTap: () => setState(() => _step = 0),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _buildPayoutTypeOption({
    required _PayoutType type,
    required IconData icon,
    required String title,
    required String description,
  }) {
    final bool isSelected = _payoutType == type;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => setState(() => _payoutType = type),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            gradient: isSelected ? _purpleGradient : null,
            color: isSelected ? null : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isSelected ? _headingPlum : _dividerLavender,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: isSelected ? Colors.white : _headingPlum,
                size: 19,
              ),

              const SizedBox(width: 11),

              Icon(
                icon,
                color: isSelected ? Colors.white : _headingPlum,
                size: 20,
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.dmSans(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: GoogleFonts.dmSans(
                        color: isSelected
                            ? const Color(0xFFEAD9EE)
                            : Colors.black54,
                        fontSize: 10,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // STEP 3: Review & Activate.
  List<Widget> _buildReviewStep() {
    final bool isBank = _payoutType == _PayoutType.bank;

    return [
      _buildStepCard(
        icon: Icons.fact_check_outlined,
        title: 'Review & Activate',
        subtitle: 'Review your information before continuing',
        child: Column(
          children: [
            const SizedBox(height: 15),

            _buildReviewInfo(
              icon: Icons.person_outline,
              title: 'Creator Identity',
              subtitle: _fullNameController.text.trim(),
            ),

            const SizedBox(height: 10),

            _buildReviewInfo(
              icon: Icons.calendar_today_outlined,
              title: 'Date of Birth',
              subtitle: _dobController.text.trim(),
            ),

            const SizedBox(height: 10),

            _buildReviewInfo(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Payout Method',
              subtitle: isBank ? 'Bank Account' : 'UPI',
            ),

            const SizedBox(height: 10),

            _buildReviewInfo(
              icon: Icons.person_outline,
              title: 'Account Holder',
              subtitle: _accountHolderController.text.trim(),
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: _dividerLavender),
              ),
              child: Column(
                children: [
                  _buildVerificationRow(
                    icon: Icons.person_outline,
                    label: 'Creator Identity',
                  ),
                  const Divider(height: 20, color: _dividerLavender),
                  _buildVerificationRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Payout Account',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'Review your details before activating monetization.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                color: Colors.black54,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),

            _buildGradientButton(
              label: 'Activate Monetization',
              icon: Icons.verified_user_outlined,
              onTap: () {
                navigatePush(
                  context,
                  WithdrawalPage(
                    availableCredits: widget.availableCredits,
                    reservedCredits: widget.reservedCredits,
                  ),
                );
              },
            ),

            const SizedBox(height: 8),

            _buildBackButton(
              label: 'Back to Payout Account',
              onTap: () => setState(() => _step = 1),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _buildReviewInfo({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _dividerLavender),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _cardLavender.withOpacity(0.55),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: _headingPlum, size: 19),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    color: Colors.black54,
                    fontSize: 10.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle.isEmpty ? 'Not provided' : subtitle,
                  style: GoogleFonts.dmSans(
                    color: Colors.black87,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.check_circle_outline, color: _headingPlum, size: 19),
        ],
      ),
    );
  }

  Widget _buildVerificationRow({
    required IconData icon,
    required String label,
  }) {
    return Row(
      children: [
        Icon(icon, color: _headingPlum, size: 19),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.dmSans(
              color: Colors.black87,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _cardLavender,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Ready',
            style: GoogleFonts.dmSans(
              color: _headingPlum,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Shared lavender card used throughout the page.
  Widget _buildStepCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardLavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: _headingPlum, size: 20),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.dmSans(
                        color: _headingPlum,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: GoogleFonts.dmSans(
                        color: Colors.black54,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          child,
        ],
      ),
    );
  }

  Widget _buildLockedStepPreview({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _cardLavender.withOpacity(0.5),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _dividerLavender.withOpacity(0.7)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: _headingPlum, size: 19),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.dmSans(
                    color: _headingPlum,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.dmSans(
                    color: Colors.black54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.lock_outline_rounded, color: _headingPlum, size: 18),
        ],
      ),
    );
  }

  // Text fields match the white input fields on the premium page.
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    IconData? prefixIcon,
    bool readOnly = false,
    TextInputType? keyboardType,
    VoidCallback? onTap,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      onTap: onTap,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      style: GoogleFonts.dmSans(color: Colors.black87, fontSize: 12.5),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.dmSans(color: Colors.black45, fontSize: 12),
        counterText: '',
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: _headingPlum, size: 18)
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _headingPlum, width: 1.2),
        ),
      ),
    );
  }

  // Purple gradient button matching LookitPremiumPage.
  Widget _buildGradientButton({
    required String label,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _purpleGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor: Colors.transparent,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 8),
                Icon(icon, color: Colors.white, size: 17),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: _headingPlum,
          side: const BorderSide(color: _headingPlum),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            color: _headingPlum,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
