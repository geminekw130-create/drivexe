import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:passageiro/features/auth/screens/otp_log_in_screen.dart';
import 'package:passageiro/features/auth/screens/forgot_password_screen.dart';
import 'package:passageiro/features/settings/domain/html_enum_types.dart';
import 'package:passageiro/helper/display_helper.dart';
import 'package:passageiro/util/dimensions.dart';
import 'package:passageiro/util/images.dart';
import 'package:passageiro/util/styles.dart';
import 'package:passageiro/features/auth/controllers/auth_controller.dart';
import 'package:passageiro/features/auth/screens/sign_up_screen.dart';
import 'package:passageiro/features/settings/screens/policy_screen.dart';
import 'package:passageiro/features/splash/controllers/config_controller.dart';
import 'package:passageiro/common_widgets/button_widget.dart';
import 'package:passageiro/common_widgets/custom_text_field.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();



  @override
  void initState() {
    super.initState();

    Get.find<AuthController>().countryDialCode = '+55';

    if(Get.find<AuthController>().getUserNumber(false).isNotEmpty) {
      phoneController.text =  Get.find<AuthController>().getUserNumber(false);
    }
    passwordController.text = Get.find<AuthController>().getUserPassword(false);

    if(passwordController.text.isNotEmpty) {
      Get.find<AuthController>().setRememberMe();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      backgroundColor: Theme.of(context).canvasColor,
      body: GetBuilder<AuthController>(builder: (authController) {
        return Center(child: SingleChildScrollView(child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Image.asset(Images.logoWithName, height: 75, width: 200)),
            const SizedBox(height: Dimensions.paddingSizeExtraLarge),

            Text(
              'ready_to_ride'.tr,
              style: textBold.copyWith(fontSize: Dimensions.fontSizeTwenty),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),

            Text(
              'log_in_message'.tr,
              style: textMedium.copyWith(color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),fontSize: Dimensions.fontSizeSmall),
              maxLines: 2,
            ),
            const SizedBox(height: Dimensions.paddingSizeSignUp),

            CustomTextField(
              isCodePicker: true,
              hintText: 'phone'.tr,
              inputType: TextInputType.phone,
              countryDialCode: authController.countryDialCode,
              controller: phoneController,
              focusNode: phoneNode,
              nextFocus: passwordNode,
              inputAction: TextInputAction.next,
              onCountryChanged: (CountryCode countryCode) {
                authController.countryDialCode = countryCode.dialCode!;
                authController.setCountryCode(countryCode.dialCode!);
                FocusScope.of(context).requestFocus(phoneNode);
              },
              autoFocus: phoneController.text.isEmpty,
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            CustomTextField(
              hintText: 'enter_password'.tr,
              inputType: TextInputType.text,
              prefixIcon: Images.lock,
              inputAction: TextInputAction.done,
              isPassword: true,
              controller: passwordController,
              focusNode: passwordNode,
            ),

            Row(children: [
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: InkWell(
                  onTap: () => authController.toggleRememberMe(),
                  child: Row(children: [
                    SizedBox(width: 20.0, child: Checkbox(
                      checkColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      activeColor: Theme.of(context).primaryColor.withValues(alpha:.125),
                      value: authController.isActiveRememberMe,
                      side: BorderSide(color: Theme.of(context).hintColor.withValues(alpha: 0.3)),
                      onChanged: (bool? isChecked) => authController.toggleRememberMe(),
                    )),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Text(
                      'remember_me'.tr,
                      style: textRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                    ),
                  ]),
                ),
              ),

              const Spacer(),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Get.to(() => const ForgotPasswordScreen());
                  },
                  child: Text('forgot_password'.tr, style: textRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).primaryColor,
                  )),
                ),
              ),
            ]),

            authController.isLoading ?
            Center(child: SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0)) :
            ButtonWidget(
              buttonText: 'log_in'.tr,
              onPressed: () {
                String phone = phoneController.text.trim();
                String password = passwordController.text.trim();

                if(phone.isEmpty){
                  showCustomSnackBar('phone_number_is_required'.tr);
                  FocusScope.of(context).requestFocus(phoneNode);
                }else if(!GetUtils.isPhoneNumber(authController.countryDialCode + phone)) {
                  showCustomSnackBar('phone_number_is_not_valid'.tr);
                  FocusScope.of(context).requestFocus(phoneNode);
                }else if(password.isEmpty) {
                  showCustomSnackBar('password_is_required'.tr);
                  FocusScope.of(context).requestFocus(passwordNode);
                }else if(password.length < 8) {
                  showCustomSnackBar('minimum_password_length_is_8'.tr);
                }else {
                  authController.login(authController.countryDialCode, phone, password);
                }
              },
              radius: 50,
            ),


            Center(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall,vertical: 8),
              child: Text('or'.tr ,style: textRegular.copyWith(color: Theme.of(context).hintColor),),
            )),

            ButtonWidget(
              showBorder: true,
              borderWidth: 1,
              transparent: true,
              buttonText: 'otp_login'.tr,
              onPressed: () => Get.to(() => const OtpLoginScreen(fromSignIn: true)),
              radius: 50,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            if(!(Get.find<ConfigController>().config?.externalSystem ?? false))...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${'do_not_have_an_account'.tr} ',
                    style: textMedium.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).hintColor,
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      Get.to(() => const SignUpScreen());
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50,30),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,

                    ),
                    child: Text('sign_up'.tr, style: textMedium.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontSize: Dimensions.fontSizeSmall,
                      decoration: TextDecoration.underline,
                      decorationColor: Theme.of(context).primaryColor
                    )),
                  )
                ],
              ),
              SizedBox(height: Dimensions.paddingSizeLarge),
            ],

            InkWell(
              onTap: ()=> Get.to(() => PolicyScreen(htmlType: HtmlType.termsAndConditions, image: Get.find<ConfigController>().config?.termsAndConditions?.image??'',)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                      "terms_and_condition".tr, style: textMedium.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontSize: Dimensions.fontSizeSmall
                  )),
                ],
              ),
            ),
          ]),
        )));
      }),
      bottomNavigationBar: GetBuilder<AuthController>(builder: (authController){
        return const SizedBox();
      }),
    ));
  }
}
