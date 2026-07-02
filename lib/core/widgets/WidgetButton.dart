import 'package:flutter/material.dart';

import '../res/AppColor.dart';
import '../res/AppStyle.dart';
import 'WidgetText.dart';

class WidgetButton extends StatelessWidget {
  const WidgetButton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

Widget primaryButton(
    {required BuildContext context,
    required String strButtonName,
    required VoidCallback? Function() callback}) {
  return Material(
    color: AppColor.colorPrimary,
    borderRadius: BorderRadius.circular(5),
    child: InkWell(
      splashColor: AppColor.colorPrimary,
      child: Container(
        width: double.maxFinite,
        padding:
            const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 10),
        decoration: BoxDecoration(
            border: Border.all(color: AppColor.colorPrimaryDark, width: 0.5),
            borderRadius: BorderRadius.circular(5)),
        child: appText(
          text: strButtonName,
          textAlign: TextAlign.center,
          style: AppStyle.txtFieldHeader
              .copyWith(fontSize: 13, color: AppColor.colorWhite),
        ),
      ),
      onTap: () {
        callback();
      },
    ),
  );
}

Widget greenSubmitButton(
    {required BuildContext context,
    required String strButtonName,
    required VoidCallback? Function() callback}) {
  return Material(
    color: AppColor.colorSubmitButton,
    borderRadius: BorderRadius.circular(5),
    child: InkWell(
      splashColor: AppColor.colorSubmitButton,
      child: Container(
        width: double.maxFinite,
        padding:
            const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 10),
        decoration: BoxDecoration(
            border: Border.all(color: AppColor.colorSubmitButton, width: 0.5),
            borderRadius: BorderRadius.circular(5)),
        child: appText(
          text: strButtonName,
          textAlign: TextAlign.center,
          style: AppStyle.txtFieldHeader
              .copyWith(fontSize: 13, color: AppColor.colorWhite),
        ),
      ),
      onTap: () {
        callback();
      },
    ),
  );
}

Widget popupSuccessButton(
    {required BuildContext context,
    required String strButtonName,
    required VoidCallback? Function() callback}) {
  return Material(
    color: AppColor.calenderprimay,
    borderRadius: BorderRadius.circular(5),
    child: InkWell(
      splashColor: AppColor.calenderprimay,
      child: Container(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
        decoration: BoxDecoration(
            border: Border.all(color: AppColor.calenderprimay, width: 0.5),
            borderRadius: BorderRadius.circular(5)),
        child: appText(
          text: strButtonName,
          textAlign: TextAlign.center,
          style: AppStyle.txtFieldHeader
              .copyWith(fontSize: 13, color: AppColor.colorWhite),
        ),
      ),
      onTap: () {
        FocusScope.of(context).unfocus();
        callback();
      },
    ),
  );
}

Widget popupFailedButton(
    {required BuildContext context,
    required String strButtonName,
    required VoidCallback? Function() callback}) {
  return Material(
    child: InkWell(
      splashColor: AppColor.colorGray,
      child: Container(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 8, bottom: 8),
        decoration: BoxDecoration(
            border: Border.all(color: AppColor.colorGrayDark, width: 0.5),
            borderRadius: BorderRadius.circular(5)),
        child: appText(
          text: strButtonName,
          textAlign: TextAlign.center,
          style: AppStyle.txtFieldHeader
              .copyWith(fontSize: 13, color: AppColor.colorBlack),
        ),
      ),
      onTap: () {
        FocusScope.of(context).unfocus();
        callback();
      },
    ),
  );
}
