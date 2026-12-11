import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:webview_flutter/webview_flutter.dart';

class LookitCreditsCheckout extends StatefulWidget {
  final int availableCredits;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String pincode;

  const LookitCreditsCheckout({
    super.key,
    required this.availableCredits,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.city = '',
    this.pincode = '',
  });

  @override
  State<LookitCreditsCheckout> createState() => _LookitCreditsCheckoutState();
}

class _LookitCreditsCheckoutState extends State<LookitCreditsCheckout> {
  static const Color plum = Color(0xFF5B1568);
  static const Color lavender = Color(0xFFD6C3DE);

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _cityController = TextEditingController();

  final TextEditingController _creditsController = TextEditingController();

  final TextEditingController _pincodeController = TextEditingController();

  bool _isLoading = false;
  int _credits = 0;
  bool _isLoadingCredits = true;

  void _clearCheckoutFields() {
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();
    _cityController.clear();
    _pincodeController.clear();
    _withdrawAmountController.clear();

    _formKey.currentState?.reset();
  }

  Future<void> _fetchCreatorSummary() async {
    try {
      final result = await APIServices().getCreatorSummary();
      final summary = result?['data'];

      int totalCredits = 0;

      if (summary is Map) {
        totalCredits = int.tryParse('${summary['total_points'] ?? 0}') ?? 0;
      } else if (result is Map) {
        totalCredits = int.tryParse('${result['total_points'] ?? 0}') ?? 0;
      }

      if (!mounted) return;

      setState(() {
        _credits = totalCredits;
        _isLoadingCredits = false;
      });

      debugPrint('TOTAL CREDITS: $_credits');
      debugPrint('RESERVED CREDITS: $reservedCredits');
      debugPrint('AVAILABLE CREDITS: $_availableCredits');
      debugPrint('AVAILABLE AMOUNT: ₹$_availableRupees');
    } catch (e) {
      debugPrint('Creator Summary Error: $e');

      if (!mounted) return;

      setState(() {
        _isLoadingCredits = false;
      });
    }
  }

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  double get _amount => _availableCredits / 50;

  final TextEditingController _withdrawAmountController =
      TextEditingController();

  double get _enteredAmount =>
      double.tryParse(_withdrawAmountController.text) ?? 0;

  String? _validateWithdrawAmount(String? value) {
    final amount = double.tryParse(value ?? '');

    if (amount == null || amount <= 0) {
      return 'Please enter a valid amount';
    }

    if (amount < 500) {
      return 'Minimum withdrawal amount is ₹500';
    }

    if (amount > _availableRupees) {
      return 'Maximum available amount is ₹${_availableRupees.toStringAsFixed(2)}';
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    _fetchCreatorSummary();

    _nameController.text = widget.name;
    _emailController.text = widget.email;
    _phoneController.text = widget.phone;
    _cityController.text = widget.city;
    _pincodeController.text = widget.pincode;
    _creditsController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _creditsController.dispose();
    _pincodeController.dispose();
    _withdrawAmountController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
            color: plum,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator ?? _requiredValidator,
          inputFormatters: inputFormatters,
          style: GoogleFonts.dmSans(fontSize: 13, color: Colors.black87),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: plum, size: 19),
            hintText: 'Enter $label',
            hintStyle: GoogleFonts.dmSans(color: Colors.black38, fontSize: 12),
            filled: true,
            fillColor: const Color(0xFFF8F3FA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Color(0xFFE8DDEC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: plum, width: 1.4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  static const int reservedCredits = 1000;

  int get _availableCredits => (_credits - reservedCredits).clamp(0, _credits);

  double get _availableRupees => _availableCredits / 50;

  Future<void> checkout() async {
    debugPrint('========== CHECKOUT BUTTON CLICKED ==========');

    if (!_formKey.currentState!.validate()) {
      debugPrint('FORM VALIDATION FAILED');
      return;
    }

    debugPrint('FORM VALIDATION SUCCESS');

    final credits = _credits;
    debugPrint('TOTAL CREDITS: $credits');
    debugPrint('AVAILABLE AMOUNT: $_availableRupees');
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (credits < 50 || credits % 50 != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Minimum 50 credits required. Enter credits in multiples of 50.',
          ),
        ),
      );
      return;
    }

    final amount = double.tryParse(_withdrawAmountController.text.trim());

    if (amount == null) {
      return;
    }

    if (amount < 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimum withdrawal amount is ₹500')),
      );
      return;
    }

    if (amount > _availableRupees) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insufficient available balance')),
      );
      return;
    }

    if (amount < 1 || amount > 100000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Amount must be between ₹1 and ₹1,00,000.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final token = await PreferenceManager.getPrefAccessToken();

      if (token.isEmpty) {
        throw Exception('Please log in again.');
      }

      final requestData = {
        'amount': amount,
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'city': _cityController.text.trim(),
        'zip_code': _pincodeController.text.trim(),
      };

      debugPrint('OMNIWARE CHECKOUT REQUEST: $requestData');

      final response = await Dio().post(
        'https://users.mpdatahub.com/api/omniware/checkout',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
        data: requestData,
      );

      debugPrint('OMNIWARE CHECKOUT RESPONSE: ${response.data}');

      // if (!mounted) return;

      // final responseData = response.data;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text(
      //       responseData is Map
      //           ? responseData['message']?.toString() ??
      //                 'Checkout request successful'
      //           : 'Checkout request successful',
      //     ),
      //     backgroundColor: Colors.green,
      //   ),
      // );
      if (!mounted) return;

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['success'] != true ||
          responseData['data'] is! Map) {
        throw Exception('Invalid checkout response from server');
      }

      final paymentData = Map<String, dynamic>.from(
        responseData['data'] as Map,
      );

      final action = paymentData['action']?.toString() ?? '';

      final fieldsData = paymentData['fields'];

      if (action.isEmpty || fieldsData is! Map || fieldsData.isEmpty) {
        throw Exception('Payment URL or payment fields are missing');
      }

      final fields = Map<String, dynamic>.from(fieldsData);

      // Log transaction identifiers only. Do not print the API key or hash.
      debugPrint('PAYMENT ID: ${paymentData['payment_id']}');
      debugPrint('ORDER ID: ${paymentData['order_id']}');
      debugPrint('PAYMENT AMOUNT: ${paymentData['amount']}');

      _clearCheckoutFields();

      _showContinueWithdrawDialog(action: action, fields: fields);
    } catch (e) {
      debugPrint('CHECKOUT ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showContinueWithdrawDialog({
    required String action,
    required Map<String, dynamic> fields,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 55),
                const SizedBox(height: 16),
                const Text(
                  'Checkout Created Successfully!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order ID: ${fields['order_id'] ?? ''}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Continue to complete your payment.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(dialogContext);

                      final result = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OmniwarePaymentPage(
                            action: action,
                            fields: fields,
                          ),
                        ),
                      );

                      if (!mounted) return;

                      // if (result == 'payment_returned') {
                      //   // Next, check the payment status using your backend API.
                      //   ScaffoldMessenger.of(context).showSnackBar(
                      //     const SnackBar(
                      //       content: Text(
                      //         'Payment response received. Checking status...',
                      //       ),
                      //     ),
                      //   );
                      // }
                      if (result == 'payment_returned') {
                        if (!mounted) return;

                        Navigator.pop(
                          context,
                        ); // Close Cash Withdrawal and return to Creator Dashboard
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: plum,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Continue to Withdraw'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCheckoutUrl(String url) async {
    final uri = Uri.tryParse(url);

    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid checkout URL')));
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open checkout page')),
      );
    }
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
              _buildHeader(),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 25),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCreditCard(),

                        const SizedBox(height: 25),

                        Text(
                          'Checkout Details',
                          style: GoogleFonts.dmSans(
                            color: plum,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Enter your details to purchase Lookit credits.',
                          style: GoogleFonts.dmSans(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 20),

                        _buildField(
                          label: 'Name',
                          controller: _nameController,
                          icon: Icons.person_outline,
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          label: 'Email Address',
                          controller: _emailController,
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }

                            if (!RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(value.trim())) {
                              return 'Enter a valid email address';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          label: 'Mobile Number',
                          controller: _phoneController,
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          label: 'City',
                          controller: _cityController,
                          icon: Icons.location_city_outlined,
                        ),

                        const SizedBox(height: 16),

                        _buildField(
                          label: 'Pincode',
                          controller: _pincodeController,
                          icon: Icons.location_on_outlined,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Pincode is required';
                            }

                            if (value.trim().length != 6) {
                              return 'Enter a valid 6-digit pincode';
                            }

                            return null;
                          },
                        ),
                        // const SizedBox(height: 16),

                        // _buildField(
                        //   label: 'Credits to Purchase',
                        //   controller: _creditsController,
                        //   icon: Icons.stars_outlined,
                        //   keyboardType: TextInputType.number,
                        //   inputFormatters: [
                        //     FilteringTextInputFormatter.digitsOnly,
                        //   ],
                        //   validator: (value) {
                        //     final credits = int.tryParse(value ?? '') ?? 0;

                        //     if (credits < 50) {
                        //       return 'Minimum 50 credits required';
                        //     }

                        //     if (credits % 50 != 0) {
                        //       return 'Enter multiples of 50 credits';
                        //     }

                        //     return null;
                        //   },
                        // ),
                        const SizedBox(height: 20),

                        _buildAmountCard(),

                        const SizedBox(height: 22),

                        _buildCheckoutButton(),

                        const SizedBox(height: 15),

                        Center(
                          child: Text(
                            'Secure payment powered by Omniware',
                            style: GoogleFonts.dmSans(
                              color: Colors.black45,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0E8F2))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(
              Icons.arrow_back,
              size: 21,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Lookit Credits',
            style: GoogleFonts.dmSans(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const Icon(Icons.stars_rounded, color: plum, size: 23),
        ],
      ),
    );
  }

  // Widget _buildCreditCard() {
  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.all(20),
  //     decoration: BoxDecoration(
  //       gradient: purpleGradient,
  //       borderRadius: BorderRadius.circular(20),
  //       boxShadow: [
  //         BoxShadow(
  //           color: plum.withValues(alpha: 0.18),
  //           blurRadius: 15,
  //           offset: const Offset(0, 6),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             const Icon(Icons.stars_rounded, color: Colors.white, size: 27),
  //             const SizedBox(width: 9),
  //             Text(
  //               'Your Lookit Credits',
  //               style: GoogleFonts.dmSans(
  //                 color: Colors.white,
  //                 fontSize: 14,
  //                 fontWeight: FontWeight.w600,
  //               ),
  //             ),
  //           ],
  //         ),

  //         const SizedBox(height: 15),

  //         // Text(
  //         //   widget.availableCredits.toString(),
  //         //   style: GoogleFonts.dmSans(
  //         //     color: Colors.white,
  //         //     fontSize: 30,
  //         //     fontWeight: FontWeight.bold,
  //         //   ),
  //         // ),
  //         Text(
  //           _isLoadingCredits ? 'Loading...' : _formatNumber(_credits),
  //           style: GoogleFonts.dmSans(
  //             color: Colors.white,
  //             fontSize: 13,
  //             fontWeight: FontWeight.w400,
  //           ),
  //         ),

  //         const SizedBox(height: 5),

  //         Text(
  //           'Current credit balance',
  //           style: GoogleFonts.dmSans(color: Colors.white70, fontSize: 11),
  //         ),

  //         const SizedBox(height: 16),

  //         Container(
  //           width: double.infinity,
  //           padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
  //           decoration: BoxDecoration(
  //             color: Colors.white.withValues(alpha: 0.15),
  //             borderRadius: BorderRadius.circular(12),
  //             border: Border.all(color: Colors.white24),
  //           ),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Text(
  //                 'Credit conversion',
  //                 style: GoogleFonts.dmSans(color: Colors.white, fontSize: 12),
  //               ),
  //               Text(
  //                 '50 credits = ₹1',
  //                 style: GoogleFonts.dmSans(
  //                   color: Colors.white,
  //                   fontSize: 13,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildCreditCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: purpleGradient,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white24),
        boxShadow: [
          BoxShadow(
            color: plum.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: lavender,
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
              const Icon(
                Icons.verified_rounded,
                color: Color(0xFF2EBD4E),
                size: 21,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            _isLoadingCredits
                ? 'Loading...'
                : ' ₹${_amount.toStringAsFixed(2)}',

            style: GoogleFonts.dmSans(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            _isLoadingCredits
                ? 'Fetching available credits'
                : '${_formatNumber(_availableCredits)} available credits',
            style: GoogleFonts.dmSans(color: lavender, fontSize: 12),
          ),

          const SizedBox(height: 15),

          Container(height: 1, color: Colors.white24),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total credits',
                style: GoogleFonts.dmSans(color: lavender, fontSize: 12),
              ),
              Text(
                _formatNumber(_credits),
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reserved credits',
                style: GoogleFonts.dmSans(color: lavender, fontSize: 12),
              ),
              Text(
                _formatNumber(reservedCredits),
                style: GoogleFonts.dmSans(
                  color: const Color(0xFFE2B33E),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          // const SizedBox(height: 12),

          // Row(
          //   children: [
          //     const Icon(
          //       Icons.lock_outline,
          //       color: Color(0xFFE2B33E),
          //       size: 17,
          //     ),
          //     const SizedBox(width: 7),
          //     Expanded(
          //       child: Text(
          //         'Conversion: 50 credits = ₹1',
          //         style: GoogleFonts.dmSans(
          //           color: const Color(0xFFE2B33E),
          //           fontSize: 12,
          //         ),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildAmountCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: lavender.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lavender),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Available Earnings',
                style: GoogleFonts.dmSans(fontSize: 13),
              ),
              Text(
                ' ₹${_amount.toStringAsFixed(2)}',
                style: GoogleFonts.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: plum,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(color: Color(0xFFC3A9CE)),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Enter Amount',
                style: GoogleFonts.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(
                width: 130,
                child: TextFormField(
                  controller: _withdrawAmountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.end,
                  decoration: InputDecoration(
                    prefixText: '₹ ',
                    hintText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  style: GoogleFonts.dmSans(
                    color: plum,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: purpleGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: _isLoading ? null : checkout,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 21,
                  width: 21,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'Proceed to Checkout',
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
}

class OmniwarePaymentPage extends StatefulWidget {
  final String action;
  final Map<String, dynamic> fields;

  const OmniwarePaymentPage({
    super.key,
    required this.action,
    required this.fields,
  });

  @override
  State<OmniwarePaymentPage> createState() => _OmniwarePaymentPageState();
}

class _OmniwarePaymentPageState extends State<OmniwarePaymentPage> {
  late final WebViewController _controller;

  bool _isLoading = true;
  bool _returnDetected = false;

  static const String returnHost = 'lookitapp.in';
  static const String returnPath = '/withdraw/status';

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            debugPrint('OMNIWARE NAVIGATION: ${request.url}');

            final uri = Uri.tryParse(request.url);

            // if (uri != null &&
            //     uri.host == returnHost &&
            //     uri.path == returnPath) {
            //   debugPrint('WITHDRAW STATUS PAGE DETECTED');

            //   _handlePaymentReturn();

            //   return NavigationDecision.prevent;
            // }

            return NavigationDecision.navigate;
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() => _isLoading = true);
            }
          },
          onPageFinished: (url) async {
            if (!mounted) return;

            setState(() => _isLoading = false);

            final uri = Uri.tryParse(url);

            // Check only the actual withdrawal status page
            if (uri?.host == 'lookitapp.in' &&
                uri?.path == '/withdraw/status') {
              await _waitForSuccessMessage();
            }
          },
          onWebResourceError: (error) {
            debugPrint('Payment WebView Error: ${error.description}');
          },
        ),
      );

    _submitPayment();
  }

  void _handlePaymentReturn() {
    if (_returnDetected || !mounted) return;

    _returnDetected = true;

    Navigator.pop(context, 'payment_returned');
  }

  Future<void> _submitPayment() async {
    final uri = Uri.tryParse(widget.action);

    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'pgbiz.omniware.in') {
      debugPrint('Invalid Omniware payment URL');
      return;
    }

    final encodedFields = Uri(
      queryParameters: widget.fields.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    ).query;

    await _controller.loadRequest(
      uri,
      method: LoadRequestMethod.post,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: Uint8List.fromList(utf8.encode(encodedFields)),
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
              _buildPaymentHeader(),

              Expanded(
                child: Stack(
                  children: [
                    WebViewWidget(controller: _controller),
                    if (_isLoading)
                      const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF5B1568),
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

  Widget _buildPaymentHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF0E8F2))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: const Icon(
              Icons.arrow_back,
              size: 21,
              color: Colors.black87,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Complete Payment',
            style: GoogleFonts.dmSans(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.account_balance_wallet_outlined,
            color: Color(0xFF5B1568),
            size: 23,
          ),
        ],
      ),
    );
  }

  Future<void> _waitForSuccessMessage() async {
    if (_returnDetected) return;

    // Wait for the webpage's React content to render
    for (int i = 0; i < 30; i++) {
      if (!mounted || _returnDetected) return;

      try {
        final result = await _controller.runJavaScriptReturningResult(
          'document.body.innerText',
        );

        final pageText = result.toString().toLowerCase();

        debugPrint('WITHDRAW STATUS TEXT: $pageText');

        if (pageText.contains('transaction success') ||
            pageText.contains('your transaction was successful')) {
          debugPrint('PAYMENT SUCCESS MESSAGE DETECTED');

          _returnDetected = true;

          await Future.delayed(const Duration(seconds: 5));

          if (!mounted) return;

          Navigator.pop(context, 'payment_returned');
          return;
        }
      } catch (e) {
        debugPrint('Unable to read withdrawal status: $e');
      }

      await Future.delayed(const Duration(milliseconds: 500));
    }
  }
}
