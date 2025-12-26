import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:passageiro/common_widgets/animated_dialog_widget.dart';
import 'package:passageiro/common_widgets/digital_payment_dialog.dart';
import 'package:passageiro/features/map/screens/map_screen.dart';
import 'package:passageiro/features/payment/screens/payment_screen.dart';
import 'package:passageiro/features/payment/screens/review_screen.dart';
import 'package:passageiro/helper/display_helper.dart';
import 'package:passageiro/util/app_constants.dart';
import 'package:passageiro/features/dashboard/screens/dashboard_screen.dart';
import 'package:passageiro/features/ride/controllers/ride_controller.dart';
import 'package:passageiro/features/splash/controllers/config_controller.dart';

class DigitalPaymentScreen extends StatefulWidget {
  final String tripId;
  final String paymentMethod;
  final bool fromParcel;
  final String tips;
  const DigitalPaymentScreen({super.key,  required this.tripId, required this.paymentMethod,  this.fromParcel = false, required this.tips});

  @override
  DigitalPaymentScreenState createState() => DigitalPaymentScreenState();
}

class DigitalPaymentScreenState extends State<DigitalPaymentScreen> {
  String? selectedUrl;
  double value = 0.0;
  final bool _isLoading = true;


  PullToRefreshController? pullToRefreshController;
  late MyInAppBrowser browser;

  @override
  void initState() {
    super.initState();

    selectedUrl = '${AppConstants.baseUrl}${AppConstants.digitalPayment}?trip_request_id=${widget.tripId}&payment_method=${widget.paymentMethod}&tips=${widget.tips}';
    _initData();
  }

  void _initData() async {
    browser = MyInAppBrowser(context, widget.tripId, widget.fromParcel);
    final settings = InAppBrowserClassSettings(
      browserSettings: InAppBrowserSettings(hideUrlBar: false),
      webViewSettings: InAppWebViewSettings(javaScriptEnabled: true, isInspectable: kDebugMode, useShouldOverrideUrlLoading: true, useOnLoadResource: true),
    );




    await browser.openUrlRequest(
      urlRequest: URLRequest(url: WebUri(selectedUrl!)),
      settings: settings,
    );
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: PopScope(canPop: false,
        onPopInvokedWithResult: (didPop, val) async {
          Get.off(() => const PaymentScreen(fromParcel: true));
          return ;
        },
        child: Scaffold(
          appBar: AppBar(title: const Text(''),backgroundColor: Theme.of(context).cardColor),
          body: Center(child: _isLoading ? SpinKitCircle(color: Theme.of(context).primaryColor, size: 40.0,) : const SizedBox.shrink()),
        ),
      ),
    );
  }

}

class MyInAppBrowser extends InAppBrowser {
  final bool fromParcel;
  final String tripId;
  final BuildContext context;

  MyInAppBrowser(this.context, this.tripId, this.fromParcel, {
    super.windowId,
    super.initialUserScripts,
  });

  bool _canRedirect = true;

  String _normalizeHost(String value) {
    String v = value.trim();
    if (v.isEmpty) {
      return '';
    }
    if (!v.contains('://')) {
      v = 'https://$v';
    }
    final Uri? uri = Uri.tryParse(v);
    if (uri == null) {
      return '';
    }
    return uri.host.toLowerCase();
  }

  bool _shouldEnforceAllowlist(String host) {
    if (host.isEmpty) {
      return false;
    }
    if (host == 'your_base_url_here') {
      return false;
    }
    if (host.contains('_')) {
      return false;
    }
    return host.contains('.') || host == 'localhost';
  }

  bool _isAllowedHost(String host, String allowedBackendHost) {
    if (host == allowedBackendHost) {
      return true;
    }

    for (final String raw in AppConstants.webViewAllowedHosts) {
      final String entry = raw.trim().toLowerCase();
      if (entry.isEmpty) {
        continue;
      }
      if (entry.startsWith('*.') && host.endsWith(entry.substring(2))) {
        return true;
      }
      if (entry.startsWith('.') && host.endsWith(entry.substring(1))) {
        return true;
      }
      if (host == entry) {
        return true;
      }
    }
    return false;
  }

  @override
  Future onBrowserCreated() async {
    if (kDebugMode) {
      print("\n\nBrowser Created!\n\n");
    }
  }

  @override
  Future onLoadStart(url) async {
    if (kDebugMode) {
      print("\n\nStarted: $url\n\n");
    }
    _pageRedirect(url.toString());
  }

  @override
  Future onLoadStop(url) async {
    pullToRefreshController?.endRefreshing();
    if (kDebugMode) {
      print("\n\nStopped: $url\n\n");
    }
    _pageRedirect(url.toString());
  }

  @override
  void onLoadError(url, code, message) {
    pullToRefreshController?.endRefreshing();
    if (kDebugMode) {
      print("Can't load [$url] Error: $message");
    }
  }

  @override
  void onProgressChanged(progress) {
    if (progress == 100) {
      pullToRefreshController?.endRefreshing();
    }
    if (kDebugMode) {
      print("Progress: $progress");
    }
  }

  @override
  void onExit() {
    if(_canRedirect) {
      Get.back();


      animatedDialogWidget(context, DigitalPaymentDialog(
        icon: Icons.clear,
        title: 'payment_failed'.tr,
        description: 'your_payment_failed'.tr,
        isFailed: true,
      ), dismissible: false, isFlip: true);
    }

    if (kDebugMode) {
      print("\n\nBrowser closed!\n\n");
    }
  }





  @override
  Future<NavigationActionPolicy> shouldOverrideUrlLoading(navigationAction) async {
    if (kDebugMode) {
      print("\n\nOverride ${navigationAction.request.url}\n\n");
    }

    final String? urlString = navigationAction.request.url?.toString();
    final Uri? uri = urlString == null ? null : Uri.tryParse(urlString);
    if (uri == null) {
      return NavigationActionPolicy.CANCEL;
    }

    final String scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      return NavigationActionPolicy.CANCEL;
    }

    final String allowedBackendHost = _normalizeHost(AppConstants.baseUrl);
    if (_shouldEnforceAllowlist(allowedBackendHost)) {
      final String host = uri.host.toLowerCase();
      if (!_isAllowedHost(host, allowedBackendHost)) {
        showCustomSnackBar('something_went_wrong_please_try_again'.tr);
        return NavigationActionPolicy.CANCEL;
      }
    }

    return NavigationActionPolicy.ALLOW;
  }

  @override
  void onLoadResource(resource) {
  }

  @override
  void onConsoleMessage(consoleMessage) {
    if (kDebugMode) {
      print("""
    console output:
      message: ${consoleMessage.message}
      messageLevel: ${consoleMessage.messageLevel.toValue()}
   """);
    }
  }

  void _pageRedirect(String url) {
    if(_canRedirect) {
      bool isSuccess = url.contains('success') && url.contains(AppConstants.baseUrl);
      bool isFailed = url.contains('fail') && url.contains(AppConstants.baseUrl);
      bool isCancel = url.contains('cancel') && url.contains(AppConstants.baseUrl);
      if(isSuccess || isFailed || isCancel) {
        _canRedirect = false;
        close();
      }
      if(isSuccess){
        if(fromParcel){
          Get.find<RideController>().updateRideCurrentState(RideState.afterAcceptRider);
          Get.find<RideController>().getRideDetails(tripId).then((value){
            Get.offAll(() => const MapScreen(fromScreen: MapScreenType.parcel));
          });
        }else {
          if(Get.find<ConfigController>().config!.reviewStatus!){
            Get.offAll(()=> ReviewScreen(tripId: tripId));

          }else{
            Get.find<RideController>().clearRideDetails();
            Get.offAll(()=> const DashboardScreen());
          }

        }
        animatedDialogWidget(context, DigitalPaymentDialog(
          icon: Icons.done,
          title: 'payment_done'.tr,
          description: 'your_payment_successfully_done'.tr,
        ), dismissible: false, isFlip: true);
      }else if(isFailed) {
        Get.back();
        animatedDialogWidget(context, DigitalPaymentDialog(
          icon: Icons.clear,
          title: 'payment_failed'.tr,
          description: 'your_payment_failed'.tr,
          isFailed: true,
        ), dismissible: false, isFlip: true);
      }else if(isCancel) {
        Get.back();
        animatedDialogWidget(context, DigitalPaymentDialog(
          icon: Icons.clear,
          title: 'payment_cancelled'.tr,
          description: 'your_payment_cancelled'.tr,
          isFailed: true,
        ), dismissible: false, isFlip: true);
      }
    }
  }
}