import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:get/get.dart';
import 'package:passageiro/common_widgets/custom_asset_image_widget.dart';
import 'package:passageiro/theme/theme_controller.dart';
import 'package:passageiro/util/dimensions.dart';
import 'package:passageiro/util/images.dart';
import 'package:passageiro/util/styles.dart';
import 'package:passageiro/features/auth/screens/reset_password_screen.dart';
import 'package:passageiro/common_widgets/app_bar_widget.dart';
import 'package:passageiro/common_widgets/body_widget.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(body: BodyWidget(
        appBar: AppBarWidget(title: 'settings'.tr, showBackButton: true),
        body: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(children: [
            Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Dimensions.paddingSize),
                  border: Border.all(color: Theme.of(context).primaryColor, width: .5)
              ),
              child: Row(children: [

                Expanded(child: ListTile(
                  title: Text('theme'.tr,style: textRegular.copyWith(
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  )),
                  leading: CustomAssetImageWidget(Images.themeLogo, width: 20, color: Theme.of(context).primaryColor),
                )),

                GetBuilder<ThemeController>(builder: (themeController){
                  return Padding(padding: const EdgeInsets.only(right: 8.0),
                    child: FlutterSwitch(
                      value: themeController.darkTheme,
                      onToggle: (value){
                        themeController.changeThemeSetting(value);
                      },
                      width: 60, height: 30,
                      activeIcon: Image.asset(Images.darkThemeIcon, color: Theme.of(context).primaryColor),
                      activeToggleColor: Theme.of(context).cardColor,
                      inactiveToggleColor: Theme.of(context).cardColor,
                      inactiveIcon: Image.asset(Images.lightThemeIcon, color: Theme.of(context).primaryColor, height: 60, width: 60, scale: 0.5),
                      inactiveColor: Colors.grey.withValues(alpha:0.25),
                      activeColor: Theme.of(context).primaryColor.withValues(alpha:0.25),
                    ),
                  );
                })
              ]),
            ),

            ListTile(
              onTap: () => Get.to(() =>  const ResetPasswordScreen(fromChangePassword: true, phoneNumber: '')),
              title: Text('change_password'.tr,style: textMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color)),
              leading: CustomAssetImageWidget(Images.passwordSvg, width: 20, height: 20, color: Theme.of(context).primaryColor),
            ),

          ]),
        ),
      )),
    );
  }
}
