import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WithdrawalPage extends StatefulWidget {
  final int availableCredits;
  final int reservedCredits;

  const WithdrawalPage({
    super.key,
    required this.availableCredits,
    required this.reservedCredits,
  });
  @override
  State<WithdrawalPage> createState() => _WithdrawalPageState();
}

class _WithdrawalPageState extends State<WithdrawalPage> {
  static const Color _creditsPurple = Color(0xFF9A2CAF);
  static const Color _activeGreen = Color(0xFF35D04A);
  static const Color _headingPlum = Color(0xFF5B1568);

  // Matching supporting colors
  static const Color _purple = _creditsPurple;
  static const Color _cardPurple = _headingPlum;
  static const Color _deepPlum = Color(0xFF3A0442);
  static const Color _lavender = Color(0xFFD6C3DE);
  static const Color _green = _activeGreen;
  static const Color _gold = Color(0xFFE6C15C);

  final _identityFormKey = GlobalKey<FormState>();
  final _payoutFormKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _aadhaarController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _confirmAccountController =
      TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _upiController = TextEditingController();

  DateTime? _dateOfBirth;
  String _payoutMethod = 'Bank Account';
  int _currentStep = 0;
  bool _identityConfirmed = false;
  bool _payoutConfirmed = false;

  static const int _minimumWithdrawal = 500;

  int get _availableRupees => widget.availableCredits ~/ 50;

  bool get _canWithdraw => _availableRupees >= _minimumWithdrawal;

  bool _isVerifyingIdentity = false;

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aadhaarController.dispose();
    _accountController.dispose();
    _confirmAccountController.dispose();
    _ifscController.dispose();
    _bankNameController.dispose();
    _upiController.dispose();
    super.dispose();
  }

  Future<void> _selectDateOfBirth() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Select date of birth',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _purple,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: _deepPlum,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null && mounted) {
      setState(() => _dateOfBirth = selected);
    }
  }

  String _dateLabel() {
    if (_dateOfBirth == null) return 'Select date of birth';

    final d = _dateOfBirth!;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: _deepPlum,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _continueFromIdentity() async {
    if (_isVerifyingIdentity) return;
    if (!_identityFormKey.currentState!.validate()) return;

    if (_dateOfBirth == null) {
      _showMessage('Please select your date of birth.');
      return;
    }

    if (!_dateOfBirth!.isBefore(DateTime.now())) {
      _showMessage('Date of birth must be before today.');
      return;
    }

    setState(() => _isVerifyingIdentity = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('pref_token');

      if (token == null || token.isEmpty) {
        _showMessage('Login token not found. Please log in again.');
        return;
      }

      final result = await APIServices().verifyIdentity(
        token: token,
        name: _nameController.text.trim(),
        dob: DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
        aadharCardNumber: _aadhaarController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _identityConfirmed = true;
        _currentStep = 1;
      });

      _showMessage(
        result['message']?.toString() ?? 'Identity verified successfully.',
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isVerifyingIdentity = false);
      }
    }
  }

  bool _isSavingPayout = false;

  Future<void> _continueFromPayout() async {
    if (_isSavingPayout) return;

    if (!_payoutFormKey.currentState!.validate()) return;

    setState(() => _isSavingPayout = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('pref_token');

      if (token == null || token.isEmpty) {
        _showMessage('Login token not found. Please log in again.');
        return;
      }

      final result = await APIServices().savePayoutAccount(
        token: token,
        payoutType: _payoutMethod == 'Bank Account' ? 'bank' : 'upi',
        accountHolderName: _payoutMethod == 'Bank Account'
            ? _bankNameController.text.trim()
            : _nameController.text.trim(),
        accountNumber: _payoutMethod == 'Bank Account'
            ? _accountController.text.trim()
            : null,
        ifscCode: _payoutMethod == 'Bank Account'
            ? _ifscController.text.trim()
            : null,
        upiId: _payoutMethod == 'UPI' ? _upiController.text.trim() : null,
      );

      if (!mounted) return;

      setState(() {
        _payoutConfirmed = true;
        _currentStep = 2;
      });

      _showMessage(
        result['message']?.toString() ?? 'Payout details saved successfully.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() => _isSavingPayout = false);
      }
    }
  }

  void _activateWithdrawal() {
    if (!_identityConfirmed || !_payoutConfirmed) {
      _showMessage('Please complete all verification steps.');
      return;
    }

    _showMessage(
      'Details validated locally. Connect your verification and payout APIs '
      'to activate withdrawals.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
                child: _buildHeader(context),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildEarningsCard(),
                      const SizedBox(height: 20),

                      if (!_canWithdraw) ...[
                        _buildMinimumWithdrawalMessage(),
                      ] else ...[
                        _buildStepIndicator(),
                        const SizedBox(height: 20),
                        if (_currentStep == 0) _buildIdentityStep(),
                        if (_currentStep == 1) _buildPayoutStep(),
                        if (_currentStep == 2) _buildReviewStep(),
                      ],

                      const SizedBox(height: 180),
                      Center(
                        child: Text(
                          'Lookit monetization policy 0.1',
                          style: GoogleFonts.dmSans(
                            fontSize: 11,
                            color: Colors.black45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget _buildHeader(BuildContext context) {
  //   return Container(
  //     width: double.infinity,
  //     color: _headingPlum,
  //     padding: EdgeInsets.only(
  //       top: MediaQuery.of(context).padding.top + 10,
  //       left: 15,
  //       right: 15,
  //       bottom: 20,
  //     ),
  //     child: Row(
  //       children: [
  //         InkWell(
  //           onTap: () {
  //             if (_currentStep > 0) {
  //               setState(() => _currentStep--);
  //             } else {
  //               Navigator.maybePop(context);
  //             }
  //           },
  //           borderRadius: BorderRadius.circular(20),
  //           child: const Padding(
  //             padding: EdgeInsets.only(right: 8, top: 3, bottom: 3),
  //             child: Icon(
  //               Icons.arrow_back_ios_new,
  //               size: 16,
  //               color: Colors.white,
  //             ),
  //           ),
  //         ),
  //         Text(
  //           'Cash Withdrawal',
  //           style: GoogleFonts.dmSans(
  //             color: Colors.white,
  //             fontSize: 15,
  //             fontWeight: FontWeight.w500,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: const Icon(Icons.arrow_back, size: 20),
        ),
        const SizedBox(width: 5),
        Text(
          "Monetization",
          style: GoogleFonts.dmSans(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildMinimumWithdrawalMessage() {
    final remainingCredits =
        (_minimumWithdrawal * 50) - widget.availableCredits;

    final remainingRupees = (remainingCredits / 50).ceil();

    final progress = (_availableRupees / _minimumWithdrawal).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lock_outline_rounded,
            color: Color.fromARGB(255, 218, 198, 222),
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            'Minimum withdrawal is ₹$_minimumWithdrawal',
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You can unlock identity verification and payout setup '
            'once your available balance reaches ₹$_minimumWithdrawal.',
            style: GoogleFonts.dmSans(
              color: Colors.white70,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your available balance',
                style: GoogleFonts.dmSans(
                  color: _gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '₹$_availableRupees / ₹$_minimumWithdrawal',
                style: GoogleFonts.dmSans(
                  color: _gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFDCCBE2),
              valueColor: const AlwaysStoppedAnimation<Color>(_green),
            ),
          ),
          const SizedBox(height: 12),

          Text(
            '₹$remainingRupees more needed to unlock withdrawals.',
            style: GoogleFonts.dmSans(
              color: _gold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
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
                color: _lavender,
                size: 22,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'AVAILABLE EARNINGS',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.verified_rounded, color: _green, size: 21),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '₹$_availableRupees',
            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '${_formatNumber(widget.availableCredits)} available credits',
            style: GoogleFonts.dmSans(color: _lavender, fontSize: 12),
          ),
          const SizedBox(height: 15),
          Container(height: 1, color: Colors.white24),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reserved credits',
                style: GoogleFonts.dmSans(color: _lavender, fontSize: 12),
              ),
              Text(
                _formatNumber(widget.reservedCredits),
                style: GoogleFonts.dmSans(
                  color: _gold,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.lock_outline, color: _gold, size: 17),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Minimum withdrawal: ₹$_minimumWithdrawal',
                  style: GoogleFonts.dmSans(color: _gold, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final labels = ['Identity', 'Payout', 'Review'];

    return Row(
      children: List.generate(labels.length, (index) {
        final complete = index < _currentStep;
        final active = index == _currentStep;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 34,
                      width: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: complete || active
                            ? _green
                            : const Color(0xFFE9E0EC),
                        shape: BoxShape.circle,
                      ),
                      child: complete
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 19,
                            )
                          : Text(
                              '${index + 1}',
                              style: GoogleFonts.dmSans(
                                color: active ? Colors.white : _deepPlum,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[index],
                      style: GoogleFonts.dmSans(
                        color: active ? _deepPlum : Colors.black54,
                        fontSize: 11,
                        fontWeight: active
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
              if (index != labels.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(bottom: 19),
                    color: index < _currentStep
                        ? _green
                        : const Color(0xFFE9E0EC),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildIdentityStep() {
    return Form(
      key: _identityFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Identity verification'),
          const SizedBox(height: 6),
          _sectionSubtitle(
            'Enter your details to set up your creator payout profile.',
          ),
          const SizedBox(height: 16),
          _buildDarkCard(
            children: [
              _fieldLabel('Full name'),
              const SizedBox(height: 7),
              _textField(
                controller: _nameController,
                hint: 'Enter your full name',
                prefixIcon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _fieldLabel('Date of birth'),
              const SizedBox(height: 7),
              InkWell(
                onTap: _selectDateOfBirth,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_outlined,
                        color: _purple,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _dateLabel(),
                          style: GoogleFonts.dmSans(
                            color: _dateOfBirth == null
                                ? Colors.black45
                                : _deepPlum,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down, color: _purple),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _fieldLabel('Aadhaar number'),
              const SizedBox(height: 7),
              _textField(
                controller: _aadhaarController,
                hint: 'Enter 12-digit Aadhaar number',
                prefixIcon: Icons.badge_outlined,
                keyboardType: TextInputType.number,
                maxLength: 12,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || !RegExp(r'^\d{12}$').hasMatch(value)) {
                    return 'Enter a valid 12-digit Aadhaar number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lock_outline, size: 15, color: _gold),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Your identity details should be handled securely. '
                      'Connect a verified identity service before collecting '
                      'real Aadhaar information.',
                      style: GoogleFonts.dmSans(
                        color: _lavender,
                        fontSize: 10.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          _greenButton(
            label: _isVerifyingIdentity
                ? 'Submitting identity...'
                : 'Continue to payout',
            icon: _isVerifyingIdentity
                ? Icons.hourglass_top_rounded
                : Icons.arrow_forward_rounded,
            onPressed: _isVerifyingIdentity ? () {} : _continueFromIdentity,
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutStep() {
    return Form(
      key: _payoutFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Payout details'),
          const SizedBox(height: 6),
          _sectionSubtitle('Choose how you want to receive your earnings.'),
          const SizedBox(height: 16),
          _buildDarkCard(
            children: [
              _fieldLabel('Payout method'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _payoutChoice(
                      title: 'Bank Account',
                      icon: Icons.account_balance_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _payoutChoice(
                      title: 'UPI',
                      icon: Icons.phone_android_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_payoutMethod == 'Bank Account') ...[
                _fieldLabel('Account holder name'),
                const SizedBox(height: 7),
                _textField(
                  controller: _bankNameController,
                  hint: 'Name on bank account',
                  prefixIcon: Icons.person_outline,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter account holder name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _fieldLabel('Account number'),
                const SizedBox(height: 7),
                _textField(
                  controller: _accountController,
                  hint: 'Enter account number',
                  prefixIcon: Icons.account_balance_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value == null || value.trim().length < 6) {
                      return 'Enter a valid account number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _fieldLabel('Confirm account number'),
                const SizedBox(height: 7),
                _textField(
                  controller: _confirmAccountController,
                  hint: 'Re-enter account number',
                  prefixIcon: Icons.verified_user_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    if (value != _accountController.text) {
                      return 'Account numbers do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                _fieldLabel('IFSC code'),
                const SizedBox(height: 7),
                _textField(
                  controller: _ifscController,
                  hint: 'Example: SBIN0001234',
                  prefixIcon: Icons.code_rounded,
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null ||
                        !RegExp(
                          r'^[A-Za-z]{4}0[A-Za-z0-9]{6}$',
                        ).hasMatch(value.trim())) {
                      return 'Enter a valid IFSC code';
                    }
                    return null;
                  },
                ),
              ] else ...[
                _fieldLabel('UPI ID'),
                const SizedBox(height: 7),
                _textField(
                  controller: _upiController,
                  hint: 'Example: name@bank',
                  prefixIcon: Icons.alternate_email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null ||
                        !RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(value.trim())) {
                      return 'Enter a valid UPI ID';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Make sure your UPI ID is active and belongs to you.',
                  style: GoogleFonts.dmSans(color: _lavender, fontSize: 11),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          _greenButton(
            label: 'Review details',
            icon: Icons.arrow_forward_rounded,
            onPressed: _continueFromPayout,
          ),
          const SizedBox(height: 10),
          _outlineButton(
            label: 'Back to identity',
            onPressed: () => setState(() => _currentStep = 0),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    final payoutSummary = _payoutMethod == 'Bank Account'
        ? 'Bank account ending ${_accountController.text.length >= 4 ? _accountController.text.substring(_accountController.text.length - 4) : _accountController.text}'
        : _upiController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Review and activate'),
        const SizedBox(height: 6),
        _sectionSubtitle(
          'Review your information before connecting the real verification flow.',
        ),
        const SizedBox(height: 16),
        _buildDarkCard(
          children: [
            _reviewRow(
              icon: Icons.person_outline,
              title: 'Identity details',
              value: _nameController.text.trim(),
              verified: _identityConfirmed,
            ),
            const SizedBox(height: 16),
            _reviewRow(
              icon: Icons.calendar_month_outlined,
              title: 'Date of birth',
              value: _dateLabel(),
              verified: _identityConfirmed,
            ),
            const SizedBox(height: 16),
            _reviewRow(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Payout method',
              value: _payoutMethod,
              verified: _payoutConfirmed,
            ),
            const SizedBox(height: 16),
            _reviewRow(
              icon: _payoutMethod == 'UPI'
                  ? Icons.phone_android_rounded
                  : Icons.account_balance_outlined,
              title: 'Payout destination',
              value: payoutSummary,
              verified: _payoutConfirmed,
            ),
            const SizedBox(height: 18),
            const Divider(color: Colors.white24),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Available balance',
                  style: GoogleFonts.dmSans(color: _lavender, fontSize: 12),
                ),
                Text(
                  '₹$_availableRupees',
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Minimum withdrawal: ₹$_minimumWithdrawal',
              style: GoogleFonts.dmSans(color: _gold, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EAF5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline, color: _purple, size: 20),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Activation and withdrawals require server-side identity '
                  'verification, payout validation, and eligibility checks. '
                  'This preview does not send your details to a server.',
                  style: GoogleFonts.dmSans(
                    color: _deepPlum,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _greenButton(
          label: 'Activate withdrawal',
          icon: Icons.lock_open_rounded,
          onPressed: _activateWithdrawal,
        ),
        const SizedBox(height: 10),
        _outlineButton(
          label: 'Edit payout details',
          onPressed: () => setState(() => _currentStep = 1),
        ),
      ],
    );
  }

  Widget _buildDarkCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.dmSans(
        color: Colors.black,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _sectionSubtitle(String subtitle) {
    return Text(
      subtitle,
      style: GoogleFonts.dmSans(
        color: Colors.black54,
        fontSize: 12,
        height: 1.5,
      ),
    );
  }

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.dmSans(
        color: _lavender,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      validator: validator,
      style: GoogleFonts.dmSans(color: _deepPlum, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.dmSans(color: Colors.black45, fontSize: 12),
        prefixIcon: Icon(prefixIcon, color: _purple, size: 19),
        filled: true,
        fillColor: Colors.white,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _lavender, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        errorStyle: GoogleFonts.dmSans(
          color: const Color(0xFFFFB5B5),
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _payoutChoice({required String title, required IconData icon}) {
    final selected = _payoutMethod == title;

    return InkWell(
      onTap: () {
        setState(() {
          _payoutMethod = title;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF70417A) : const Color(0xFF42104E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _green : Colors.white24,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(
                color: Colors.white,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (selected) ...[
              const SizedBox(height: 5),
              const Icon(Icons.check_circle, color: _green, size: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _reviewRow({
    required IconData icon,
    required String title,
    required String value,
    required bool verified,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: _lavender, size: 21),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.dmSans(color: _lavender, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                value.isEmpty ? 'Not provided' : value,
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Icon(
          verified ? Icons.check_circle : Icons.pending_outlined,
          color: verified ? _green : _gold,
          size: 19,
        ),
      ],
    );
  }

  Widget _greenButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: _green,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _purple,
          side: const BorderSide(color: _purple),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
