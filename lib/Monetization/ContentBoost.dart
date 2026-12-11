import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/utils/PreferencesManager.dart';
import 'package:makkalcalendar/models/contentmodels.dart';

class _DurationOption {
  final String label;
  final String extraViews;
  final int credits;

  const _DurationOption({
    required this.label,
    required this.extraViews,
    required this.credits,
  });
}

class ContentBoostPage extends StatefulWidget {
  const ContentBoostPage({super.key});

  @override
  State<ContentBoostPage> createState() => _ContentBoostPageState();
}

class _ContentBoostPageState extends State<ContentBoostPage> {
  // Same palette as LookitPremiumPage so both pages read as one flow.
  static const Color _headingPlum = Color(0xFF5B1568);
  static const Color _cardLavender = Color(0xFFD6C3DE);
  static const Color _dividerLavender = Color(0xFFC3A9CE);
  static const Color _deepPlum = Color(0xFF3A0442);

  static const LinearGradient _purpleGradient = LinearGradient(
    colors: [Color(0xFFCA11EA), Color(0xFF720A84)],
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
  );

  int _credits = 0;
  bool _isLoadingCredits = true;

  List<MyContentModel> _contents = [];

  int _selectedContent = -1;

  final List<_DurationOption> _durations = const [
    _DurationOption(
      label: '1 day',
      extraViews: '500 extra views',
      credits: 900,
    ),
    _DurationOption(
      label: '10 days',
      extraViews: '1,500 extra views',
      credits: 1150,
    ),
    _DurationOption(
      label: '30 days',
      extraViews: '6,000 extra views',
      credits: 2000,
    ),
  ];

  int _selectedDuration = 0;

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }

  void _showBoostSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 65,
                  width: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F7EC),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Color(0xFF2EBD4E),
                    size: 42,
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  'Content Boosted!',
                  style: GoogleFonts.dmSans(
                    color: _headingPlum,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  'Your content was boosted successfully.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext); // Close dialog
                      Navigator.pop(context); // Return to Creator Dashboard
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _headingPlum,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, dynamic>? _myPostsResponse;
  bool _isLoadingPosts = true;

  Future<Map<String, dynamic>> boostPost({
    required int postId,
    required int duration,
    required String type,
  }) async {
    final token = await PreferenceManager.getPrefAccessToken();

    if (token.isEmpty) {
      throw Exception('Token not found. Please log in again.');
    }

    try {
      final response = await Dio().post(
        'https://users.mpdatahub.com/api/post-duration',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
        data: {'post_id': postId, 'duration': duration, 'type': type},
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      final data = e.response?.data;

      throw Exception(
        data is Map
            ? data['message'] ?? 'Unable to boost content'
            : 'Unable to boost content',
      );
    }
  }

  @override
  void initState() {
    super.initState();
    fetchCreatorCredits();
    fetchMyPostsArticles();
  }

  Future<void> fetchMyPostsArticles() async {
    try {
      final response = await APIServices().getMyPostsArticles();

      debugPrint('MY POSTS RESPONSE: $response');

      final List<dynamic> data = response['data'] ?? [];

      if (!mounted) return;

      setState(() {
        _myPostsResponse = response;

        _contents = data
            .map(
              (item) =>
                  MyContentModel.fromJson(Map<String, dynamic>.from(item)),
            )
            .toList();

        _selectedContent = _contents.isNotEmpty ? 0 : -1;
      });
    } catch (e) {
      debugPrint('MY POSTS ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPosts = false;
          for (var content in _contents) {
            debugPrint('CONTENT ID: ${content.id}');
            debugPrint('CONTENT TYPE: ${content.type}');
            debugPrint('CONTENT TITLE: ${content.title}');
          }
        });
      }
    }
  }

  Future<void> fetchCreatorCredits() async {
    try {
      final result = await APIServices().getCreatorSummary();

      final summary = result['data'];

      final credits = int.tryParse('${summary['total_points'] ?? 0}') ?? 0;

      debugPrint('LOOKIT CREDITS: $credits');

      if (!mounted) return;

      setState(() {
        _credits = credits;
      });
    } catch (e) {
      debugPrint('FAILED TO FETCH CREDITS: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCredits = false;
        });
      }
    }
  }

  bool _isBoosting = false;

  Future<void> submitBoost(_DurationOption selected) async {
    debugPrint('========== BOOST STARTED ==========');

    if (_selectedContent < 0 || _selectedContent >= _contents.length) {
      debugPrint('ERROR: No content selected');
      return;
    }

    final content = _contents[_selectedContent];

    final String type = (content.type ?? '').trim().toLowerCase();
    final int? postId = int.tryParse(content.id ?? '');

    debugPrint('SELECTED CONTENT ID: $postId');
    debugPrint('SELECTED CONTENT TYPE: $type');
    debugPrint('SELECTED TITLE: ${content.title}');
    debugPrint('SELECTED DURATION: ${selected.label}');

    if (postId == null || postId <= 0) {
      debugPrint('ERROR: Invalid post ID');
      return;
    }
    if (!['post', 'updates', 'articles'].contains(type)) {
      debugPrint('ERROR: Invalid content type: $type');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Invalid content type: $type')));
      return;
    }

    setState(() {
      _isBoosting = true;
    });

    try {
      debugPrint('SENDING BOOST API REQUEST...');

      final response = await boostPost(
        postId: postId,
        duration: int.parse(selected.label.split(' ').first),
        type: type,
      );

      debugPrint('BOOST API SUCCESS: $response');

      if (!mounted) return;

      if (response['success'] == true) {
        await fetchCreatorCredits();

        if (!mounted) return;

        _showBoostSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Unable to boost content',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      await fetchCreatorCredits();
    } catch (e) {
      debugPrint('BOOST API FAILED: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Boost failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isBoosting = false;
        });
      }
    }

    debugPrint('========== BOOST FINISHED ==========');
  }

  @override
  Widget build(BuildContext context) {
    final selectedDuration = _durations[_selectedDuration];
    final canRedeem = selectedDuration.credits <= _credits;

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
                  _buildHeader(context),

                  const SizedBox(height: 18),

                  _buildBoostCard(),

                  const SizedBox(height: 16),

                  Text(
                    'Select content',
                    style: GoogleFonts.dmSans(
                      color: _headingPlum,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _buildContentCard(),

                  const SizedBox(height: 16),

                  Text(
                    'Boost duration',
                    style: GoogleFonts.dmSans(
                      color: _headingPlum,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),

                  const SizedBox(height: 15),

                  _buildDurationCard(),

                  const SizedBox(height: 16),

                  _buildBoostButton(selectedDuration, canRedeem),

                  const SizedBox(height: 10),

                  Center(
                    child: Text(
                      canRedeem
                          ? 'You have ${_formatNumber(_credits)} credits available'
                          : 'You need ${_formatNumber(selectedDuration.credits - _credits)} more credits',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(
                        color: Colors.black45,
                        fontSize: 11.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),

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

  // Header matches LookitPremiumPage / MonetizationDashboard.
  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: const Icon(Icons.arrow_back, size: 20),
        ),
        const SizedBox(width: 5),
        Text(
          'Content Boost',
          style: GoogleFonts.dmSans(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // Hero card uses the same gradient, icon+title+description, and credits
  // strip pattern as LookitPremiumPage's "Go premium" card.
  Widget _buildBoostCard() {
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
                Icons.rocket_launch_outlined,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Get seen by more people',
                style: GoogleFonts.dmSans(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            'Boosted content is shown higher in feeds and to a wider audience.',
            style: GoogleFonts.dmSans(
              color: const Color(0xFFD6BFD9),
              fontSize: 11,
              fontWeight: FontWeight.normal,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 12),

          // Credits display styled like the dashboard credits container.
          Container(
            width: double.infinity,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: const Color(0xFF9A2CAF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lookit credits',
                  style: GoogleFonts.dmSans(color: Colors.white, fontSize: 13),
                ),
                Text(
                  _isLoadingCredits
                      ? 'Loading credits...'
                      : _formatNumber(_credits),
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Content list rebuilt as one lavender card with checkmark-circle rows,
  // matching LookitPremiumPage's plans card exactly.
  Widget _buildContentCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardLavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: List.generate(_contents.length, (index) {
          final content = _contents[index];
          final isSelected = _selectedContent == index;
          final isLast = index == _contents.length - 1;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? const Radius.circular(22) : Radius.zero,
                    bottom: isLast ? const Radius.circular(22) : Radius.zero,
                  ),
                  onTap: () {
                    setState(() {
                      _selectedContent = index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        // Selection icon
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? _headingPlum
                                : Colors.transparent,
                            border: Border.all(color: _headingPlum, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 15,
                                )
                              : null,
                        ),

                        const SizedBox(width: 10),

                        // Content image
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child:
                              content.image != null &&
                                  content.image!.startsWith('http')
                              ? Image.network(
                                  content.image!,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox(
                                    width: 48,
                                    height: 48,
                                    child: Icon(Icons.image_not_supported),
                                  ),
                                )
                              : const SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Icon(Icons.image_outlined),
                                ),
                        ),

                        const SizedBox(width: 10),

                        // Title and statistics
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                content.title ?? 'Untitled',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.dmSans(
                                  color: Colors.black87,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Row(
                                children: [
                                  const Icon(
                                    Icons.favorite_border,
                                    size: 14,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    content.likesCount ?? '0',
                                    style: GoogleFonts.dmSans(fontSize: 11),
                                  ),
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.visibility_outlined,
                                    size: 14,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    content.viewCount ?? '0',
                                    style: GoogleFonts.dmSans(fontSize: 11),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: _dividerLavender,
                  indent: 16,
                  endIndent: 16,
                ),
            ],
          );
        }),
      ),
    );
  }

  // Duration list in the same lavender card style, with the extra-views
  // subtitle and credit cost on the right like LookitPremiumPage's price.
  Widget _buildDurationCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardLavender,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: List.generate(_durations.length, (index) {
          final duration = _durations[index];
          final isSelected = _selectedDuration == index;
          final isLast = index == _durations.length - 1;

          return Column(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.vertical(
                    top: index == 0 ? const Radius.circular(22) : Radius.zero,
                    bottom: isLast ? const Radius.circular(22) : Radius.zero,
                  ),
                  onTap: () {
                    setState(() {
                      _selectedDuration = index;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected
                                ? _headingPlum
                                : Colors.transparent,
                            border: Border.all(color: _headingPlum, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 15,
                                )
                              : null,
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                duration.label,
                                style: GoogleFonts.dmSans(
                                  color: Colors.black87,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                duration.extraViews,
                                style: GoogleFonts.dmSans(
                                  color: Colors.black54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        Text(
                          '${_formatNumber(duration.credits)} credits',
                          style: GoogleFonts.dmSans(
                            color: _headingPlum,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: _dividerLavender,
                  indent: 16,
                  endIndent: 16,
                ),
            ],
          );
        }),
      ),
    );
  }

  // Boost button uses the same gradient-filled DecoratedBox + ElevatedButton
  // pattern as LookitPremiumPage's redeem button, including the
  // insufficient-credits snackbar.
  Widget _buildBoostButton(_DurationOption selected, bool canRedeem) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _purpleGradient,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ElevatedButton(
          onPressed: () {
            if (_isBoosting) return;

            if (_isLoadingCredits || _isLoadingPosts) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Please wait while data is loading.'),
                    backgroundColor: _deepPlum,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              return;
            }

            if (_selectedContent == -1 || _contents.isEmpty) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    content: Text('Please select a post to boost.'),
                    backgroundColor: _deepPlum,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              return;
            }

            if (!canRedeem) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      'You need '
                      '${_formatNumber(selected.credits - _credits)} '
                      'more credits.',
                    ),
                    backgroundColor: _deepPlum,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 3),
                  ),
                );
              return;
            }

            submitBoost(selected);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
          child: _isBoosting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  'Boost for ${selected.label} - '
                  '${_formatNumber(selected.credits)} credits',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
