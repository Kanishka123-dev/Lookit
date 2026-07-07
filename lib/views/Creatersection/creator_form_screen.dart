import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_holo_date_picker/flutter_holo_date_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:makkalcalendar/Providers/Channelprovider.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';
import 'package:makkalcalendar/core/APIConfig.dart';
import 'package:makkalcalendar/core/res/AppColor.dart';
import 'package:makkalcalendar/core/res/AppStyle.dart';
import 'package:makkalcalendar/core/utils/AppNavigator.dart';
import 'package:makkalcalendar/core/utils/Constants.dart';
import 'package:makkalcalendar/core/utils/Support.dart';
import 'package:makkalcalendar/core/utils/theme_store.dart';
import 'package:makkalcalendar/core/widgets/WidgetPopup.dart';
import 'package:makkalcalendar/views/Creatersection/Contentstatus.dart';
import 'package:makkalcalendar/views/Creatersection/CreaterForm.dart';
import 'package:makkalcalendar/views/lookit/share/videoplayer.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:makkalcalendar/models/CategoryModelList.dart';
import 'package:makkalcalendar/models/Createrdashmodel.dart';
import 'package:makkalcalendar/models/home/Trendingnews.dart';
import 'package:video_player/video_player.dart';

class CreatorFormScreen extends StatefulWidget {
  const CreatorFormScreen({super.key});

  @override
  State<CreatorFormScreen> createState() => _CreatorFormScreenState();
}

class _CreatorFormScreenState extends State<CreatorFormScreen> {
  ContentType? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<Channelstore>();
      await provider.fetchmainCategories();
      await provider.fetchnewscategories("224");
      if (!mounted) return;
      setState(() {
        _selected =
            provider.visibleTabs.isNotEmpty ? provider.visibleTabs.first : null;
      });
    });
  }

  String _label(ContentType type) {
    switch (type) {
      case ContentType.news:
        return 'Breaking News';
      case ContentType.article:
        return 'Article';
      case ContentType.poster:
        return 'Poster';
      case ContentType.polls:
        return 'Polls';
      case ContentType.video:
        return 'Video';
    }
  }

  String _labelhighlight(ContentType type) {
    switch (type) {
      case ContentType.news:
        return 'Write & publish';
      case ContentType.article:
        return 'Write & publish';
      case ContentType.poster:
        return 'Visual content';
      case ContentType.video:
        return 'Visual content';
      case ContentType.polls:
        return 'Poll & Votes';
    }
  }

  String appBarTitle = "Create News";
  String appBarSubTitle = "Breaking & Latest Updates";

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<Channelstore>();
    final tabs = provider.visibleTabs;

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final primaryText = isDark ? Colors.white : Colors.black;
          final secondaryText = isDark ? Colors.white70 : Colors.black54;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF2A1A4A) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              backgroundColor: bgColor,
              elevation: 0,
              toolbarHeight: 60,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(
                  height: 1,
                  color: borderColor,
                ),
              ),
              leading: GestureDetector(
                onTap: () => navigatePop(context),
                child: Container(
                  width: 25,
                  height: 20,
                  margin: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      border: Border.all(
                        width: 2,
                        color: borderColor,
                      ),
                      color: boxColor,
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.chevron_left, color: TextColor, size: 24),
                ),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appBarTitle,
                    style: GoogleFonts.dmSans(
                        fontSize: 14,
                        color: TextColor,
                        fontWeight: FontWeight.w500),
                  ),
                  Text(
                    appBarSubTitle,
                    style: GoogleFonts.dmSans(
                        fontSize: 10,
                        color: highlihtColor,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              // actions: [
              //   TextButton(
              //     onPressed: () {},
              //     child: const Text('Preview',
              //     ),
              //   ),
              // ],
            ),
            body: Column(
              children: [
                // ---- Category tabs (only visible ones from provider) ----
                SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: tabs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final type = tabs[index];
                      final isSelected = type == _selected;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selected = type;
                            appBarTitle = _label(type);
                            appBarSubTitle = _labelhighlight(type);
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 10),
                          decoration: BoxDecoration(
                            border: Border.all(width: 1, color: borderColor),
                            gradient: isSelected
                                ? const LinearGradient(colors: [
                                    Color(0xFF720A84),
                                    Color(0xFFCA11EA),
                                  ])
                                : null,
                            color: isSelected ? null : boxColor,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _label(type),
                            style: GoogleFonts.dmSans(
                              color: isSelected ? Colors.white : TextColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Expanded(
                  child: _selected == null
                      ? Center(
                          child: Container(
                          height: MediaQuery.of(context).size.width * 0.75,
                          width: MediaQuery.of(context).size.width * 0.75,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  width: 1,
                                  color: ThemeStore.isDark
                                      ? Color(0XFF1E1E24)
                                      : const Color(0xFFEAEAEA)),
                              color: ThemeStore.isDark
                                  ? Color(0XFF131316)
                                  : const Color(0xFFF6F6F6)),
                          child: Column(
                            children: [
                              Lottie.asset("assets/lottie/categoryloading.json",
                                  width:
                                      MediaQuery.of(context).size.width * 0.50,
                                  height:
                                      MediaQuery.of(context).size.width * 0.50,
                                  repeat: false),
                              SizedBox(
                                height: 10,
                              ),
                              Text(
                                "Your post access loading...",
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  color: ThemeStore.isDark
                                      ? AppColor.colorlighthighlight
                                      : AppColor.colorBlack,
                                ),
                              ),
                            ],
                          ),
                        ))
                      : _buildForm(_selected!),
                ),
              ],
            ),
          );
        });
  }

  Widget _buildForm(ContentType type) {
    switch (type) {
      case ContentType.article:
        return const _ArticleForm(submitLabel: 'Publish Article');
      case ContentType.news:
        return const _SingleCategoryForm(
          submitLabel: 'Publish News',
        );
      case ContentType.poster:
        return const Postupdatefrom(
          submitLabel: 'Post Poster',
          captionStyle: true,
        );
      case ContentType.polls:
        return CreatePollPage(
          submitLabel: 'Create Poll',
        );

      case ContentType.video:
        return Postupdatevideo(
          submitLabel: 'Post Video',
        );
    }
  }
}

class _ArticleForm extends StatefulWidget {
  final String submitLabel;
  final bool captionStyle;

  const _ArticleForm({required this.submitLabel, this.captionStyle = false});

  @override
  State<_ArticleForm> createState() => _ArticleFormState();
}

class _ArticleFormState extends State<_ArticleForm> {
  Articlecategories? _mainCategoryId;
  Articlecategories? _subCategoryId;
  Articlecategories? _categoryId;
  bool loading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  File? croppedimage;
  final _picker = ImagePicker();
  final QuillController quillController = QuillController.basic();
  final FocusNode editorFocusNode = FocusNode();
  final ScrollController editorScrollController = ScrollController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    quillController.dispose();
    editorFocusNode.dispose();
    editorScrollController.dispose();
    super.dispose();
  }

  Future<void> getEditorData() async {
    try {
      setState(() => loading = true);
      print("step1");

      final title = _titleCtrl.text.trim();
      final userid = Constants.strUserId;
      final plainText = quillController.document.toPlainText().trim();

      if (_subCategoryId == null) {
        failedSnackBar(context: context, strMessage: "Please select category");
        return;
      }
      print("step1");

      if (title.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter title");
        return;
      }

      if (croppedimage == null) {
        failedSnackBar(context: context, strMessage: "Please upload the image");
        return;
      }

      if (plainText.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter content");
        return;
      }

      final categoryid = _subCategoryId!.id.toString();
      // final contentJson = jsonEncode(
      //   quillController.document.toDelta().toJson(),
      // );

      final Map<String, dynamic> data = {
        "title": title,
        "message": plainText,
        "user_id": userid,
        "category_id": categoryid,
      };

      print("step1");

      if (croppedimage != null) {
        data["web_thumbnail"] = await MultipartFile.fromFile(
          croppedimage!.path,
          filename: croppedimage!.path.split('/').last,
        );
      }

      final formData = FormData.fromMap(data);

      final value = await APIServices().postarticleandupadte(formData);

      if (!mounted) return;

      if (value.code == 200) {
        await context.read<Channelstore>().fetchrelatedarticles();
        await context.read<Channelstore>().refreshfetchcontentlist();

        if (!mounted) return;

        navigatePushReplacement(
          context,
          Contentstatus(), // use correct screen widget
        );
      } else {
        failedSnackBar(
          context: context,
          strMessage: value.message ?? "Something went wrong",
        );
      }
    } catch (e) {
      if (!mounted) return;
      failedSnackBar(context: context, strMessage: e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          initAspectRatio: CropAspectRatioPreset.ratio16x9,
        ),
        IOSUiSettings(
          title: "Crop Image",
        ),
      ],
    );

    if (cropped != null) {
      setState(() {
        croppedimage = File(cropped.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<Channelstore>();
    final catprovider = context.read<Channelstore>();
    final mainCategories = provider.listmainCategories;
    final subCategories = provider.listSubCategories;

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);
          return SingleChildScrollView(
            // keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _ImageUploadBox(
                    image: croppedimage,
                    height: 169,
                    width: 300,
                    isDark: isDark,
                    onTap: _pickImage,
                  ),
                  const SizedBox(height: 8),
                  _DropdownField(
                    hint: "Select Category",
                    value: _mainCategoryId,
                    items: provider.listmainCategories,
                    isDark: isDark,
                    onChanged: (value) {
                      setState(() {
                        _mainCategoryId = value;
                      });
                      catprovider
                          .fetchsubcategories(_mainCategoryId!.id.toString());
                    },
                  ),
                  _DropdownField(
                    hint: "Select Sub category",
                    value: _subCategoryId,
                    isDark: isDark,
                    items: provider.listSubCategories,
                    onChanged: (value) {
                      setState(() {
                        _subCategoryId = value;
                      });
                    },
                  ),
                  CustomTextField(
                    hint: "Article Title",
                    controller: _titleCtrl,
                    maxLength: 100,
                    showWordCount: true,
                  ),
                  const SizedBox(height: 5),
                  Center(
                    child: QuillSimpleToolbar(
                      controller: quillController,
                      config: QuillSimpleToolbarConfig(
                        multiRowsDisplay: false,

                        // Hide unwanted buttons
                        showFontFamily: false,
                        showFontSize: false,
                        showBackgroundColorButton: false,
                        showColorButton: false,
                        showCodeBlock: false,
                        showInlineCode: false,
                        showSubscript: false,
                        showSuperscript: false,
                        showSearchButton: false,
                        showClearFormat: false,
                        showListCheck: false,
                        showHeaderStyle: false,
                        showUndo: false,
                        showRedo: false,
                        showStrikeThrough: false,
                        showListNumbers: false,

                        // Keep only required buttons
                        showBoldButton: true,
                        showItalicButton: true,
                        showUnderLineButton: true,
                        showCenterAlignment: true,
                        showRightAlignment: false,

                        // Remove dividers
                        showDividers: false,
                        toolbarSectionSpacing: 0,
                        sectionDividerSpace: 0,
                        sectionDividerColor: Colors.transparent,
                        toolbarIconAlignment: WrapAlignment.start,

                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),

                        buttonOptions: QuillSimpleToolbarButtonOptions(
                          base: QuillToolbarBaseButtonOptions(
                            iconSize: 12,
                            iconTheme: QuillIconTheme(
                              iconButtonUnselectedData: IconButtonData(
                                color: TextColor,
                                style: ButtonStyle(
                                  minimumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  maximumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  padding: const WidgetStatePropertyAll(
                                    EdgeInsets.all(2),
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  backgroundColor: WidgetStatePropertyAll(
                                    boxColor,
                                  ),
                                  side: WidgetStatePropertyAll(
                                    BorderSide(
                                      color: borderColor,
                                    ),
                                  ),
                                  shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              iconButtonSelectedData: IconButtonData(
                                color: TextColor,
                                style: ButtonStyle(
                                  minimumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  maximumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  padding: const WidgetStatePropertyAll(
                                    EdgeInsets.all(2),
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  backgroundColor: WidgetStatePropertyAll(
                                    AppColor.appbartitlecolor,
                                  ),
                                  side: WidgetStatePropertyAll(
                                    BorderSide(
                                      color: borderColor,
                                    ),
                                  ),
                                  shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    height: 200,
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    // padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0B0B0F) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0XFF232330)
                            : const Color(0xFFEAEAEA),
                      ),
                    ),
                    child: QuillEditor(
                      controller: quillController,
                      focusNode: editorFocusNode,
                      scrollController: editorScrollController,
                      config: QuillEditorConfig(
                        placeholder:
                            "Start writing your News here. Share your thoughts, stories, and insights with the Lookit community...",
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        expands: true,
                        autoFocus: false,
                        customStyles: DefaultStyles(
                          paragraph: DefaultTextBlockStyle(
                            TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 15,
                              height: 1.5,
                            ),
                            const HorizontalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            null,
                          ),
                          placeHolder: DefaultTextBlockStyle(
                            TextStyle(
                              color: isDark
                                  ? const Color(0XFF7E7E8F)
                                  : const Color(0xFF555555),
                              fontSize: 15,
                              height: 1.5,
                            ),
                            const HorizontalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  loading
                      ? Container(
                          height: 60,
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFF720A84),
                                  Color(0xFFCA11EA),
                                ],
                              ),
                              border: Border.all(
                                  width: 0.3, color: AppColor.colorboxcolor)),
                          child: Center(
                              child: CircularProgressIndicator(
                            strokeWidth: 0.8,
                            color: AppColor.colorwhite,
                          )),
                        )
                      : GestureDetector(
                          onTap: () {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }

                            getEditorData();
                          },
                          child: Container(
                            height: 60,
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF720A84),
                                    Color(0xFFCA11EA),
                                  ],
                                ),
                                border: Border.all(
                                    width: 0.3, color: AppColor.colorboxcolor)),
                            child: Center(
                              child: Text(
                                widget.submitLabel,
                                style: GoogleFonts.dmSans(
                                    color: AppColor.colorwhite,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15),
                              ),
                            ),
                          ),
                        ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        });
  }
}

class _SingleCategoryForm extends StatefulWidget {
  final String submitLabel;
  final bool captionStyle;
  const _SingleCategoryForm(
      {required this.submitLabel, this.captionStyle = false});

  @override
  State<_SingleCategoryForm> createState() => _SingleCategoryFormState();
}

class _SingleCategoryFormState extends State<_SingleCategoryForm> {
  Articlecategories? _categoryId;
  bool loading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  File? croppedimage;
  final _picker = ImagePicker();
  final QuillController quillController = QuillController.basic();
  final FocusNode editorFocusNode = FocusNode();
  final ScrollController editorScrollController = ScrollController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    quillController.dispose();
    editorFocusNode.dispose();
    editorScrollController.dispose();
    super.dispose();
  }

  Future<void> getEditorData() async {
    try {
      setState(() => loading = true);

      final title = _titleCtrl.text.trim();
      final userid = Constants.strUserId;
      final plainText = quillController.document.toPlainText().trim();

      if (_categoryId == null) {
        failedSnackBar(context: context, strMessage: "Please select category");
        return;
      }

      if (title.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter title");
        return;
      }

      if (croppedimage == null) {
        failedSnackBar(context: context, strMessage: "Please upload the image");
        return;
      }

      if (plainText.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter content");
        return;
      }

      final categoryid = _categoryId!.id;

      // final contentJson = jsonEncode(
      //   quillController.document.toDelta().toJson(),
      // );

      final Map<String, dynamic> data = {
        "title": title,
        "message": plainText,
        "user_id": userid,
        "category_id": categoryid,
      };

      if (croppedimage != null) {
        data["web_thumbnail"] = await MultipartFile.fromFile(
          croppedimage!.path,
          filename: croppedimage!.path.split('/').last,
        );
      }

      final formData = FormData.fromMap(data);

      final value = await APIServices().postarticleandupadte(formData);

      if (!mounted) return;

      if (value.code == 200) {
        await context.read<Channelstore>().fetchrelatedarticles();
        await context.read<Channelstore>().refreshfetchcontentlist();

        if (!mounted) return;

        navigatePushReplacement(
          context,
          Contentstatus(), // use correct screen widget
        );
      } else {
        failedSnackBar(
          context: context,
          strMessage: value.message ?? "Something went wrong",
        );
      }
    } catch (e) {
      if (!mounted) return;
      failedSnackBar(context: context, strMessage: e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          initAspectRatio: CropAspectRatioPreset.ratio16x9,
        ),
        IOSUiSettings(
          title: "Crop Image",
        ),
      ],
    );

    if (cropped != null) {
      setState(() {
        croppedimage = File(cropped.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<Channelstore>();

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _ImageUploadBox(
                    image: croppedimage,
                    height: 169,
                    width: 300,
                    isDark: isDark,
                    onTap: _pickImage,
                  ),
                  const SizedBox(height: 8),
                  _DropdownField(
                    hint: "Select Category",
                    value: _categoryId,
                    isDark: isDark,
                    items: provider.listnewscategories,
                    onChanged: (value) {
                      setState(() {
                        _categoryId = value;
                      });
                    },
                  ),
                  CustomTextField(
                    hint: "News Title goes here...",
                    controller: _titleCtrl,
                    maxLength: 100,
                    showWordCount: true,
                  ),
                  const SizedBox(height: 5),
                  Center(
                    child: QuillSimpleToolbar(
                      controller: quillController,
                      config: QuillSimpleToolbarConfig(
                        multiRowsDisplay: false,

                        // Hide unwanted buttons
                        showFontFamily: false,
                        showFontSize: false,
                        showBackgroundColorButton: false,
                        showColorButton: false,
                        showCodeBlock: false,
                        showInlineCode: false,
                        showSubscript: false,
                        showSuperscript: false,
                        showSearchButton: false,
                        showClearFormat: false,
                        showListCheck: false,
                        showHeaderStyle: false,
                        showUndo: false,
                        showRedo: false,
                        showStrikeThrough: false,
                        showListNumbers: false,

                        // Keep only required buttons
                        showBoldButton: true,
                        showItalicButton: true,
                        showUnderLineButton: true,
                        showCenterAlignment: true,
                        showRightAlignment: false,

                        // Remove dividers
                        showDividers: false,
                        toolbarSectionSpacing: 0,
                        sectionDividerSpace: 0,
                        sectionDividerColor: Colors.transparent,
                        toolbarIconAlignment: WrapAlignment.start,

                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),

                        buttonOptions: QuillSimpleToolbarButtonOptions(
                          base: QuillToolbarBaseButtonOptions(
                            iconSize: 12,
                            iconTheme: QuillIconTheme(
                              iconButtonUnselectedData: IconButtonData(
                                color: TextColor,
                                style: ButtonStyle(
                                  minimumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  maximumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  padding: const WidgetStatePropertyAll(
                                    EdgeInsets.all(2),
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  backgroundColor: WidgetStatePropertyAll(
                                    boxColor,
                                  ),
                                  side: WidgetStatePropertyAll(
                                    BorderSide(
                                      color: borderColor,
                                    ),
                                  ),
                                  shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              iconButtonSelectedData: IconButtonData(
                                color: TextColor,
                                style: ButtonStyle(
                                  minimumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  maximumSize: const WidgetStatePropertyAll(
                                    Size(28, 28),
                                  ),
                                  padding: const WidgetStatePropertyAll(
                                    EdgeInsets.all(2),
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  backgroundColor: WidgetStatePropertyAll(
                                    AppColor.appbartitlecolor,
                                  ),
                                  side: WidgetStatePropertyAll(
                                    BorderSide(
                                      color: borderColor,
                                    ),
                                  ),
                                  shape: WidgetStatePropertyAll(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    height: 200,
                    margin: EdgeInsets.symmetric(horizontal: 15),
                    // padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF0B0B0F) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0XFF232330)
                            : const Color(0xFFEAEAEA),
                      ),
                    ),
                    child: QuillEditor(
                      controller: quillController,
                      focusNode: editorFocusNode,
                      scrollController: editorScrollController,
                      config: QuillEditorConfig(
                        placeholder:
                            "Start writing your News here. Share your thoughts, stories, and insights with the Lookit community...",
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        expands: true,
                        autoFocus: false,
                        customStyles: DefaultStyles(
                          paragraph: DefaultTextBlockStyle(
                            TextStyle(
                              color: isDark ? Colors.white : Colors.black87,
                              fontSize: 15,
                              height: 1.5,
                            ),
                            const HorizontalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            null,
                          ),
                          placeHolder: DefaultTextBlockStyle(
                            TextStyle(
                              color: isDark
                                  ? const Color(0XFF7E7E8F)
                                  : const Color(0xFF555555),
                              fontSize: 15,
                              height: 1.5,
                            ),
                            const HorizontalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            const VerticalSpacing(0, 0),
                            null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  loading
                      ? Container(
                          height: 60,
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFF720A84),
                                  Color(0xFFCA11EA),
                                ],
                              ),
                              border: Border.all(
                                  width: 0.3, color: AppColor.colorboxcolor)),
                          child: Center(
                              child: CircularProgressIndicator(
                            strokeWidth: 0.8,
                            color: AppColor.colorwhite,
                          )),
                        )
                      : GestureDetector(
                          onTap: () {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }

                            getEditorData();
                          },
                          child: Container(
                            height: 60,
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF720A84),
                                    Color(0xFFCA11EA),
                                  ],
                                ),
                                border: Border.all(
                                    width: 0.3, color: AppColor.colorboxcolor)),
                            child: Center(
                              child: Text(
                                widget.submitLabel,
                                style: GoogleFonts.dmSans(
                                    color: AppColor.colorwhite,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15),
                              ),
                            ),
                          ),
                        )
                ],
              ),
            ),
          );
        });
  }
}

class Postupdatefrom extends StatefulWidget {
  final String submitLabel;
  final bool captionStyle;
  const Postupdatefrom({required this.submitLabel, this.captionStyle = false});

  @override
  State<Postupdatefrom> createState() => PostupdatefromState();
}

class PostupdatefromState extends State<Postupdatefrom> {
  Articlecategories? _categoryId;
  bool loading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  File? croppedimage;
  final _picker = ImagePicker();
  final FocusNode editorFocusNode = FocusNode();

  List<Articlecategories> dropdowndata = [
    Articlecategories.fromJson({
      "id": "NEWS",
      "name": "News",
    }),
    Articlecategories.fromJson({
      "id": "ENTERTAINMENT",
      "name": "Entertainment",
    }),
    Articlecategories.fromJson({
      "id": "SPORTS",
      "name": "Sports",
    }),
    Articlecategories.fromJson({
      "id": "TECHNOLOGY",
      "name": "Technology",
    }),
    Articlecategories.fromJson({
      "id": "LIFESTYLE",
      "name": "Lifestyle",
    }),
    Articlecategories.fromJson({
      "id": "EDUCATION",
      "name": "Education",
    }),
    Articlecategories.fromJson({
      "id": "HEALTH",
      "name": "Health",
    }),
    Articlecategories.fromJson({
      "id": "TRAVEL",
      "name": "Travel",
    }),
    Articlecategories.fromJson({
      "id": "FOOD",
      "name": "Food",
    }),
    Articlecategories.fromJson({
      "id": "FASHION",
      "name": "Fashion",
    }),
    Articlecategories.fromJson({
      "id": "BUSINESS",
      "name": "Business",
    }),
    Articlecategories.fromJson({
      "id": "SCIENCE",
      "name": "Science",
    }),
    Articlecategories.fromJson({
      "id": "ARTS",
      "name": "Arts",
    }),
    Articlecategories.fromJson({
      "id": "POLITICS",
      "name": "Politics",
    }),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    editorFocusNode.dispose();
    super.dispose();
  }

  Future<void> getEditorData() async {
    try {
      setState(() => loading = true);

      final title = _titleCtrl.text.trim();
      final userid = Constants.strUserId;
      final desc = _descCtrl.text.trim();

      if (_categoryId == null) {
        failedSnackBar(context: context, strMessage: "Please select category");
        return;
      }

      if (title.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter title");
        return;
      }

      if (croppedimage == null) {
        failedSnackBar(context: context, strMessage: "Please upload the image");
        return;
      }

      if (desc.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter content");
        return;
      }

      final categoryid = _categoryId!.id;

      final contentJson = desc;
      print(contentJson);

      final Map<String, dynamic> data = {
        "title": title,
        "description": contentJson,
        "user_id": userid,
        "category": categoryid,
        "type": "image",
      };

      if (croppedimage != null) {
        data["image"] = await MultipartFile.fromFile(
          croppedimage!.path,
          filename: croppedimage!.path.split('/').last,
        );
      }

      final formData = FormData.fromMap(data);

      final value = await APIServices().postupdatepost(formData);

      if (!mounted) return;

      if (value.code == 200) {
        await context.read<Channelstore>().fetchrelatedarticles();
        await context.read<Channelstore>().refreshfetchcontentlist();

        if (!mounted) return;

        navigatePushReplacement(
          context,
          Contentstatus(), // use correct screen widget
        );
      } else {
        failedSnackBar(
          context: context,
          strMessage: value.message ?? "Something went wrong",
        );
      }
    } catch (e) {
      if (!mounted) return;
      failedSnackBar(context: context, strMessage: e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          initAspectRatio: CropAspectRatioPreset.square,
        ),
        IOSUiSettings(
          title: "Crop Image",
        ),
      ],
    );

    if (cropped != null) {
      setState(() {
        croppedimage = File(cropped.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<Channelstore>();

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 5),
                  _ImageUploadBox(
                    image: croppedimage,
                    height: 300,
                    width: 300,
                    isDark: isDark,
                    onTap: _pickImage,
                  ),
                  const SizedBox(height: 5),
                  _DropdownField(
                    hint: "Select Category",
                    value: _categoryId,
                    isDark: isDark,
                    items: dropdowndata,
                    onChanged: (value) {
                      setState(() {
                        _categoryId = value;
                      });
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 15.0, left: 15.0, bottom: 6.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Add Title",
                        style: GoogleFonts.dmSans(
                            color: highlihtColor, fontSize: 10),
                      ),
                    ),
                  ),
                  CustomTextField(
                    hint: "Enter poster title...",
                    controller: _titleCtrl,
                    maxLength: 50,
                    showWordCount: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 15.0, left: 15.0, bottom: 6.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Short description",
                        style: GoogleFonts.dmSans(
                            color: highlihtColor, fontSize: 10),
                      ),
                    ),
                  ),
                  CustomTextField(
                    hint: "Short description",
                    controller: _descCtrl,
                    maxLength: 100,
                    maxLines: 3,
                    showWordCount: true,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  loading
                      ? Container(
                          height: 60,
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFF720A84),
                                  Color(0xFFCA11EA),
                                ],
                              ),
                              border: Border.all(
                                  width: 0.3, color: AppColor.colorboxcolor)),
                          child: Center(
                              child: CircularProgressIndicator(
                            strokeWidth: 0.8,
                            color: AppColor.colorwhite,
                          )),
                        )
                      : GestureDetector(
                          onTap: () {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }

                            getEditorData();
                          },
                          child: Container(
                            height: 60,
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF720A84),
                                    Color(0xFFCA11EA),
                                  ],
                                ),
                                border: Border.all(
                                    width: 0.3, color: AppColor.colorboxcolor)),
                            child: Center(
                              child: Text(
                                widget.submitLabel,
                                style: GoogleFonts.dmSans(
                                    color: AppColor.colorwhite,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15),
                              ),
                            ),
                          ),
                        )
                ],
              ),
            ),
          );
        });
  }
}

class Postupdatevideo extends StatefulWidget {
  final String submitLabel;
  final bool captionStyle;
  const Postupdatevideo({required this.submitLabel, this.captionStyle = false});

  @override
  State<Postupdatevideo> createState() => PostupdatevideoState();
}

class PostupdatevideoState extends State<Postupdatevideo> {
  Articlecategories? _categoryId;
  bool loading = false;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  File? croppedimage;
  final _picker = ImagePicker();
  final FocusNode editorFocusNode = FocusNode();
  File? selectedVideo;
  File? pickedVideo;
  File? thumbnailImage;
  VideoPlayerController? videoController;
  File? selectedThumbnail;

  Future<void> _pickVideo() async {
    final video = await _picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (video == null) return;

    videoController?.dispose();

    final controller = VideoPlayerController.file(
      File(video.path),
    );

    await controller.initialize();

    setState(() {
      selectedVideo = File(video.path);
      videoController = controller;
    });
  }

  Future<void> pickAnotherVideo() async {
    setState(() {
      selectedVideo = null;
      selectedThumbnail = null;
    });

    final XFile? file = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
    );

    if (file == null) return;

    setState(() {
      selectedVideo = File(file.path);
      selectedThumbnail = null;
    });
  }

  List<Articlecategories> dropdowndata = [
    Articlecategories.fromJson({
      "id": "NEWS",
      "name": "News",
    }),
    Articlecategories.fromJson({
      "id": "ENTERTAINMENT",
      "name": "Entertainment",
    }),
    Articlecategories.fromJson({
      "id": "SPORTS",
      "name": "Sports",
    }),
    Articlecategories.fromJson({
      "id": "TECHNOLOGY",
      "name": "Technology",
    }),
    Articlecategories.fromJson({
      "id": "LIFESTYLE",
      "name": "Lifestyle",
    }),
    Articlecategories.fromJson({
      "id": "EDUCATION",
      "name": "Education",
    }),
    Articlecategories.fromJson({
      "id": "HEALTH",
      "name": "Health",
    }),
    Articlecategories.fromJson({
      "id": "TRAVEL",
      "name": "Travel",
    }),
    Articlecategories.fromJson({
      "id": "FOOD",
      "name": "Food",
    }),
    Articlecategories.fromJson({
      "id": "FASHION",
      "name": "Fashion",
    }),
    Articlecategories.fromJson({
      "id": "BUSINESS",
      "name": "Business",
    }),
    Articlecategories.fromJson({
      "id": "SCIENCE",
      "name": "Science",
    }),
    Articlecategories.fromJson({
      "id": "ARTS",
      "name": "Arts",
    }),
    Articlecategories.fromJson({
      "id": "POLITICS",
      "name": "Politics",
    }),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    videoController?.dispose();
    editorFocusNode.dispose();
    super.dispose();
  }

  Future<void> getEditorData() async {
    try {
      setState(() => loading = true);

      final title = _titleCtrl.text.trim();
      final userid = Constants.strUserId;
      final desc = _descCtrl.text.trim();

      if (_categoryId == null) {
        failedSnackBar(context: context, strMessage: "Please select category");
        return;
      }

      if (title.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter title");
        return;
      }

      // if (croppedimage == null) {
      //   failedSnackBar(context: context, strMessage: "Please upload the image");
      //   return;
      // }

      if (desc.isEmpty) {
        failedSnackBar(context: context, strMessage: "Please enter content");
        return;
      }

      final categoryid = _categoryId!.id;

      final contentJson = desc;
      print(contentJson);

      final Map<String, dynamic> data = {
        "title": title,
        "description": contentJson,
        "user_id": userid,
        "category": categoryid,
        "type": "VIDEO",
      };

      if (selectedVideo != null) {
        data["video_url"] = await MultipartFile.fromFile(
          selectedVideo!.path,
          filename: selectedVideo!.path.split('/').last,
        );
      }

      if (selectedThumbnail != null) {
        data["image"] = await MultipartFile.fromFile(
          selectedThumbnail!.path,
          filename: selectedThumbnail!.path.split('/').last,
        );
      }

      final formData = FormData.fromMap(data);

      final value = await APIServices().postupdatepost(formData);

      if (!mounted) return;

      if (value.code == 200) {
        await context.read<Channelstore>().fetchrelatedarticles();
        await context.read<Channelstore>().refreshfetchcontentlist();

        if (!mounted) return;

        navigatePushReplacement(
          context,
          Contentstatus(), // use correct screen widget
        );
      } else {
        failedSnackBar(
          context: context,
          strMessage: value.message ?? "Something went wrong",
        );
      }
    } catch (e) {
      if (!mounted) return;
      failedSnackBar(context: context, strMessage: e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: image.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: "Crop Image",
          toolbarColor: AppColor.colorPrimary,
          toolbarWidgetColor: Colors.white,
          lockAspectRatio: true,
          initAspectRatio: CropAspectRatioPreset.square,
        ),
        IOSUiSettings(
          title: "Crop Image",
        ),
      ],
    );

    if (cropped != null) {
      setState(() {
        croppedimage = File(cropped.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<Channelstore>();

    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selectedVideo != null) ...[
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        "Preview video",
                        style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: TextColor),
                      ),
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Column(
                      children: [
                        CustomSquareVideoPlayer(
                          videoFile: selectedVideo!,
                          autoPlay: true,
                          size: MediaQuery.of(context).size.width * 0.90,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                              color: boxColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor, width: 1)),
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.center,
                                child: Text(
                                  "Get Thumbnail from video",
                                  style: GoogleFonts.dmSans(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: TextColor),
                                ),
                              ),
                              Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 15),
                                child: VideoThumbnailTimeline(
                                  videoFile: selectedVideo!,
                                  boxcolor: boxColor,
                                  bordercolor: borderColor,
                                  onThumbnailSelected: (thumb, position) {
                                    selectedThumbnail = thumb;
                                    setState(() {});
                                  },
                                ),
                              ),
                              const SizedBox(height: 5),
                              _ImageUploadBox(
                                image: selectedThumbnail,
                                height: 300,
                                width: 300,
                                isDark: isDark,
                                onTap: _pickImage,
                              ),
                              const SizedBox(height: 5),
                            ],
                          ),
                        )
                      ],
                    ),
                  ],
                  if (selectedVideo == null)
                    VideoUploadBox(
                      height: 200,
                      onTap: _pickVideo,
                      isDark: isDark,
                    ),
                  _DropdownField(
                    hint: "Select Category",
                    value: _categoryId,
                    isDark: isDark,
                    items: dropdowndata,
                    onChanged: (value) {
                      setState(() {
                        _categoryId = value;
                      });
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 15.0, left: 15.0, bottom: 6.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Add Title",
                        style: GoogleFonts.dmSans(
                            color: highlihtColor, fontSize: 10),
                      ),
                    ),
                  ),
                  CustomTextField(
                    hint: "Enter poster title...",
                    controller: _titleCtrl,
                    maxLength: 100,
                    showWordCount: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                        right: 15.0, left: 15.0, bottom: 6.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Short Caption",
                        style: GoogleFonts.dmSans(
                            color: highlihtColor, fontSize: 10),
                      ),
                    ),
                  ),
                  CustomTextField(
                    hint: "Descri goes here...",
                    controller: _descCtrl,
                    maxLength: 100,
                    maxLines: 3,
                    showWordCount: true,
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  loading
                      ? Container(
                          height: 60,
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 15),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFF720A84),
                                  Color(0xFFCA11EA),
                                ],
                              ),
                              border: Border.all(
                                  width: 0.3, color: AppColor.colorboxcolor)),
                          child: Center(
                              child: CircularProgressIndicator(
                            strokeWidth: 0.8,
                            color: AppColor.colorwhite,
                          )),
                        )
                      : GestureDetector(
                          onTap: () {
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }

                            getEditorData();
                          },
                          child: Container(
                            height: 60,
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                gradient: const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF720A84),
                                    Color(0xFFCA11EA),
                                  ],
                                ),
                                border: Border.all(
                                    width: 0.3, color: AppColor.colorboxcolor)),
                            child: Center(
                              child: Text(
                                widget.submitLabel,
                                style: GoogleFonts.dmSans(
                                    color: AppColor.colorwhite,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 15),
                              ),
                            ),
                          ),
                        )
                ],
              ),
            ),
          );
        });
  }
}

class CreatePollPage extends StatefulWidget {
  final String submitLabel;
  const CreatePollPage({super.key, required this.submitLabel});

  @override
  State<CreatePollPage> createState() => _CreatePollPageState();
}

class _CreatePollPageState extends State<CreatePollPage> {
  final _formKey = GlobalKey<FormState>();
  bool loading = false;
  final TextEditingController questionController = TextEditingController();

  final List<TextEditingController> optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  void addOption() {
    if (optionControllers.length < 10) {
      setState(() {
        optionControllers.add(TextEditingController());
      });
    }
  }

  void removeOption(int index) {
    if (optionControllers.length > 2) {
      setState(() {
        optionControllers[index].dispose();
        optionControllers.removeAt(index);
      });
    }
  }

  @override
  void dispose() {
    questionController.dispose();

    for (var controller in optionControllers) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> getEditorData() async {
    try {
      setState(() => loading = true);

      if (startDate == null) {
        failedtoast("Please select start date");
        return;
      }

      if (endDate == null) {
        failedtoast("Please select end date");
        return;
      }

      final body = {
        "user_id": Constants.strUserId,
        "question": questionController.text,
        "option_1": optionControllers[0].text,
        "option_2": optionControllers[1].text,
        "option_3":
            optionControllers.length > 2 ? optionControllers[2].text : "",
        "option_4":
            optionControllers.length > 3 ? optionControllers[3].text : "",
        "option_5":
            optionControllers.length > 4 ? optionControllers[4].text : "",
        "option_6":
            optionControllers.length > 5 ? optionControllers[5].text : "",
        "option_7":
            optionControllers.length > 6 ? optionControllers[6].text : "",
        "option_8":
            optionControllers.length > 7 ? optionControllers[7].text : "",
        "option_9":
            optionControllers.length > 8 ? optionControllers[8].text : "",
        "option_10":
            optionControllers.length > 9 ? optionControllers[9].text : "",
        "start_date": startDate?.toIso8601String(),
        "end_date": endDate?.toIso8601String(),
      };

      debugPrint(body.toString());

      final formData = FormData.fromMap(body);

      final value = await APIServices().postupdatepollvote(formData);

      if (!mounted) return;

      if (value.code == 200) {
        await context.read<Channelstore>().fetchrelatedarticles();
        await context.read<Channelstore>().refreshfetchcontentlist();
        if (!mounted) return;
        navigatePushReplacement(
          context,
          Contentstatus(), // use correct screen widget
        );
      } else {
        failedSnackBar(
          context: context,
          strMessage: value.message ?? "Something went wrong",
        );
      }
    } catch (e) {
      if (!mounted) return;
      failedSnackBar(context: context, strMessage: e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  DateTime? startDate;
  DateTime? endDate;

  Future<void> _pickDate(bool isStart) async {
    final DateTime now = DateTime.now();

    DateTime? picked = await DatePicker.showSimpleDatePicker(
      context,
      initialDate: isStart ? (startDate ?? now) : (endDate ?? startDate ?? now),
      firstDate: isStart ? DateTime(2020) : startDate!,
      lastDate: DateTime(now.year + 5),
      dateFormat: "dd-MMMM-yyyy",
      looping: false,
      locale: DateTimePickerLocale.en_us,
      titleText: isStart ? "Select Start Date" : "Select End Date",
      cancelText: "Cancel",
      confirmText: "OK",
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;

          // Reset end date if invalid
          if (endDate != null && endDate!.isBefore(startDate!)) {
            endDate = null;
          }
        } else {
          endDate = picked;
        }
      });
    }
  }

  String _format(DateTime? date) {
    if (date == null) return "Select Date";
    return "${date.day.toString().padLeft(2, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.year}";
  }

  Widget _dateField({
    required String title,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color:
              ThemeStore.isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6),
          border: Border.all(
              color: ThemeStore.isDark
                  ? Color(0XFF1E1E24)
                  : const Color(0xFFEAEAEA)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 20,
                color: ThemeStore.isDark
                    ? Color.fromARGB(255, 255, 255, 255)
                    : const Color(0xFF1B1B1B)),
            const SizedBox(width: 10),
            Text(
              date == null ? title : _format(date),
              style: TextStyle(
                color: ThemeStore.isDark
                    ? Color.fromARGB(255, 255, 255, 255)
                    : const Color(0xFF1B1B1B),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);
          return Scaffold(
            backgroundColor: bgColor,
            body: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: buildDatePicker(
                              label: "Start Date",
                              date: startDate,
                              onTap: () => _pickDate(true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildDatePicker(
                              label: "End Date",
                              date: endDate,
                              onTap: () {
                                if (startDate == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          "Please select Start Date first"),
                                    ),
                                  );
                                  return;
                                }

                                _pickDate(false);
                              },
                            ),
                          ),
                        ],
                      ),
                      // Row(
                      //   children: [
                      //     Expanded(
                      //       child: buildDatePicker(
                      //         label: "Start Date",
                      //         date: startDate,
                      //         onTap: () => _pickDate(true),
                      //       ),
                      //     ),
                      //     const SizedBox(width: 12),
                      //     Expanded(
                      //       child: buildDatePicker(
                      //         label: "End Date",
                      //         date: endDate,
                      //         onTap: startDate == null
                      //             ? () => ScaffoldMessenger.of(context)
                      //                     .showSnackBar(
                      //                   const SnackBar(
                      //                     content: Text(
                      //                         "Please select Start Date first"),
                      //                   ),
                      //                 )
                      //             : () => _pickDate(false),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Create Question",
                            style: GoogleFonts.dmSans(
                                color: highlihtColor, fontSize: 10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: questionController,
                        maxLength: 50,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        decoration: commonInputDecoration(
                          hintText: "Enter your question",
                          isDark: isDark,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter your question";
                          }
                          return null;
                        },
                      ),
                      // const SizedBox(height: 10),

                      const SizedBox(height: 10),
                      ...List.generate(optionControllers.length, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          // padding: const EdgeInsets.only(bottom: 5),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5.0),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "Option ${index + 1}",
                                    style: GoogleFonts.dmSans(
                                        color: highlihtColor, fontSize: 10),
                                  ),
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: optionControllers[index],
                                      maxLength: 15,
                                      style: GoogleFonts.dmSans(
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                      decoration: commonInputDecoration(
                                        hintText: "Option ${index + 1}",
                                        isDark: isDark,
                                      ),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return "Option ${index + 1} is required";
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  if (index >= 2)
                                    IconButton(
                                      onPressed: () => removeOption(index),
                                      icon: const Icon(Icons.close,
                                          color: Colors.red),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      if (optionControllers.length < 10)
                        GestureDetector(
                          onTap: addOption,
                          child: Container(
                            height: 40,
                            width: double.infinity,
                            margin: EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: boxColor,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: borderColor, width: 1),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              "Add Option (${optionControllers.length}/10)",
                              style: GoogleFonts.dmSans(
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      SizedBox(
                        height: 15,
                      ),
                      loading
                          ? Container(
                              height: 60,
                              width: double.infinity,
                              margin: EdgeInsets.symmetric(horizontal: 15),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5),
                                  gradient: const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF720A84),
                                      Color(0xFFCA11EA),
                                    ],
                                  ),
                                  border: Border.all(
                                      width: 0.3,
                                      color: AppColor.colorboxcolor)),
                              child: Center(
                                  child: CircularProgressIndicator(
                                strokeWidth: 0.8,
                                color: AppColor.colorwhite,
                              )),
                            )
                          : GestureDetector(
                              onTap: () {
                                if (!_formKey.currentState!.validate()) {
                                  return;
                                }

                                getEditorData();
                              },
                              child: Container(
                                height: 60,
                                width: double.infinity,
                                margin: EdgeInsets.symmetric(horizontal: 15),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    gradient: const LinearGradient(
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                      colors: [
                                        Color(0xFF720A84),
                                        Color(0xFFCA11EA),
                                      ],
                                    ),
                                    border: Border.all(
                                        width: 0.3,
                                        color: AppColor.colorboxcolor)),
                                child: Center(
                                  child: Text(
                                    widget.submitLabel,
                                    style: GoogleFonts.dmSans(
                                        color: AppColor.colorwhite,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 15),
                                  ),
                                ),
                              ),
                            )
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  Widget buildDatePicker({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: ThemeStore.isDark
                  ? Color(0XFF555555)
                  : const Color(0xFF555555)),
        ),
        const SizedBox(height: 6),
        _dateField(
          title: label,
          date: date,
          onTap: onTap,
        ),
      ],
    );
  }
}

class _ImageUploadBox extends StatelessWidget {
  final File? image;
  final double height;
  final double width;
  final VoidCallback onTap;
  final String label;
  final bool isDark;

  const _ImageUploadBox({
    required this.image,
    required this.height,
    required this.onTap,
    required this.isDark,
    this.width = 0,
    this.label = 'Upload Cover Image',
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0xFF0B0B0F) : Colors.white;
    final borderColor =
        isDark ? const Color(0XFF232330) : const Color(0xFFEAEAEA);
    final iconColor = isDark ? const Color(0XFF7E7E8F) : Colors.grey;
    final titleColor = isDark ? Colors.white70 : Colors.black54;
    final subTitleColor = isDark ? Colors.white38 : Colors.black38;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width == 0 ? width : double.infinity,
        height: height,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: image != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  image!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 32,
                    color: iconColor,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'JPG, PNG · Max 5MB',
                    style: TextStyle(
                      color: subTitleColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class VideoUploadBox extends StatelessWidget {
  final double height;
  final double width;
  final VoidCallback onTap;
  final String label;
  final bool isDark;

  const VideoUploadBox({
    super.key,
    required this.height,
    required this.onTap,
    required this.isDark,
    this.width = 300,
    this.label = 'Upload Video',
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark ? const Color(0xFF0B0B0F) : Colors.white;
    final borderColor =
        isDark ? const Color(0XFF232330) : const Color(0xFFEAEAEA);
    final iconColor = isDark ? const Color(0XFF7E7E8F) : Colors.grey;
    final titleColor = isDark ? Colors.white70 : Colors.black54;
    final subTitleColor = isDark ? Colors.white38 : Colors.black38;

    return GestureDetector(
      onTap: onTap,
      child: Center(
        child: Container(
          width: width,
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.video_file, size: 32, color: iconColor),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: titleColor, fontSize: 16)),
              const SizedBox(height: 4),
              Text('MP4, MOV, AVI, WMV',
                  style: TextStyle(color: subTitleColor, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String hint;
  final Articlecategories? value;
  final bool isDark;
  final List<Articlecategories> items;
  final ValueChanged<Articlecategories?> onChanged;

  const _DropdownField({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<Articlecategories>(
          isExpanded: true,
          value: value,
          hint: Text(
            hint,
            style: GoogleFonts.dmSans(
              fontSize: 15,
              color: isDark ? const Color(0XFF7E7E8F) : const Color(0xFF555555),
            ),
          ),
          items: items.map((category) {
            return DropdownMenuItem<Articlecategories>(
              value: category,
              child: Text(
                category.name ?? "",
                style: GoogleFonts.dmSans(
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          buttonStyleData: ButtonStyleData(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0B0B0F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color:
                    isDark ? const Color(0XFF232330) : const Color(0xFFEAEAEA),
              ),
            ),
          ),
          iconStyleData: IconStyleData(
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: isDark ? const Color(0XFF7E7E8F) : const Color(0xFF555555),
            ),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 250,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0B0B0F) : Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 48,
          ),
        ),
      ),
    );
  }
}

class CustomTextField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final int? maxLength;
  final bool showWordCount;

  const CustomTextField({
    super.key,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
    this.maxLength,
    this.showWordCount = false,
  });

  int _wordCount(String text) {
    if (text.trim().isEmpty) return 0;
    return text.trim().split(RegExp(r'\s+')).length;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: ThemeStore.isDarkNotifier,
        builder: (context, value, child) {
          final isDark = ThemeStore.isDark;
          final bgColor = isDark ? Color(0XFF0B0B0F) : const Color(0xFFF8F4F1);
          final boxColor = isDark ? Color(0XFF131316) : const Color(0xFFF6F6F6);
          final borderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFFEAEAEA);
          final bannerborderColor =
              isDark ? Color(0XFF1E1E24) : const Color(0xFF3B1F6B);
          final TextColor =
              isDark ? Color(0XFFDDDDDD) : const Color(0xFF1B1B1B);
          final highlihtColor =
              isDark ? Color(0XFF555555) : const Color(0xFF555555);

          return ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, child) {
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 15),
                child: TextFormField(
                    controller: controller,
                    maxLines: maxLines,
                    maxLength: maxLength,
                    cursorColor: isDark ? Colors.white : kPurple,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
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
                          color: TextColor,
                        ),
                      );
                    },
                    decoration:
                        commonInputDecoration(hintText: hint, isDark: isDark)),
              );
            },
          );
        });
  }
}
