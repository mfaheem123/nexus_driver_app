import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:bot_toast/bot_toast.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:driver_app_alpha/Component/Network/baseUrl.dart';
import 'package:driver_app_alpha/Component/Network/interceptor.dart';
import 'package:driver_app_alpha/Component/Network/loader.dart';
import 'package:get/get_core/src/get_main.dart' as getx;
import 'package:get/get.dart' as getx;
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../routes/app_pages.dart';

final String baseUrl = Environment().config.baseUrl;
final String apiUrl = Environment().config.apiUrl;
final String imageUrl = Environment().config.imageUrl;
final String slashImageUrl = Environment().config.slashImageUrl;
final String socketUrl = Environment().config.socketUrl;

String checkImageUrl(String type) =>
    "https://bloodlines.gologonow.app/uploads$type/default.png";

const String groupPlaceholder =
    "https://www.kindpng.com/picc/m/419-4196045_group-head-avatar-icon-group-png-transparent-png.png";

class Api {
  static final Api singleton = Api._internal();
  factory Api() {
    return singleton;
  }

  Api._internal();

  var sp = GetStorage();
  Future<dynamic> interceptorGet(String url,
      {fullUrl, queryParameters, firstTime = false}) async {
    Dio dio = Dio(BaseOptions(
      connectTimeout: Duration(seconds: 50),
      receiveTimeout: Duration(seconds: 50),
    ));
    dio.interceptors.add(
      RetryOnConnectionChangeInterceptor(
          requestRetry: DioConnectivityRequestRetry(
            dio: dio,
            connectivity: Connectivity(),
          ),
          firstTime: firstTime),
    );
    dio.options.headers['Authorization'] = "Bearer ${sp.read('token')}";

    if (url != "") {
      try {
        final response = await dio.get(
          fullUrl ?? apiUrl + url,
          queryParameters: queryParameters,
          options: Options(
            headers: {
              Headers.acceptHeader: "application/json",
            },
          ),
        );
        return response;
      } on SocketException {
        BotToast.showText(text: 'No Internet connection');
        return null;
      } on DioException catch (e) {
        if (e.response != null) {
          return returnResponse(e.response!);
        }
        return null;
      }
    }
  }

  Future<dynamic> get(String url,
      {fullUrl, queryParameters, auth = false}) async {
    Dio dio = Dio(BaseOptions(
        connectTimeout: Duration(seconds: 50),
        receiveTimeout: Duration(seconds: 50),
        method: "GET"));
    print('Api Get, url $url');
    print("user auth token :: ${sp.read('token')}");
    print("api url :: ${fullUrl ?? apiUrl + url}");

    if (auth == false) {
      
      dio.options.headers['Authorization'] = "Bearer ${sp.read('token')}";
    }
    try {
      final response = await dio.get(
        fullUrl ?? apiUrl + url,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            Headers.acceptHeader: "application/json",
          },
        ),
      );
      return response;
    } on SocketException {
      BotToast.showText(text: 'No Internet connection');
      return null;
    } on DioException catch (e) {
      if (e.response != null) {
        return returnResponse(e.response!);
      }
      return null;
    }
  }

  Future<dynamic> delete(String url, {isProgressShow = false}) async {
    if (isProgressShow == false) {
      BotToast.showLoading();
    }
    Dio dio = Dio(BaseOptions(
      connectTimeout: Duration(seconds: 50),
      receiveTimeout: Duration(seconds: 50),
    ));
    dio.options.headers['Authorization'] = "Bearer ${sp.read('token')}";
    dio.options.headers['Connection'] = "keep-alive";

    try {
      var response = await dio.delete(
        apiUrl + url,
        options: Options(
          method: 'DELETE',
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );
      Future.delayed(Duration(seconds: 1), () {
        if (isProgressShow == false) {
          BotToast.closeAllLoading();
        }
      });
      return response;
    } on SocketException {
      Future.delayed(Duration(seconds: 1), () {
        if (isProgressShow == false) {
          BotToast.closeAllLoading();
        }
      });
      BotToast.showText(text: 'No Internet connection');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout) {
        BotToast.closeAllLoading();
        BotToast.showText(text: "Connection Timeout Exception");
        throw Exception("Connection Timeout Exception");
      }
      Future.delayed(Duration(seconds: 1), () {
        if (isProgressShow == false) {
          BotToast.closeAllLoading();
        }
      });
      if (e.response != null) {
        return returnResponse(e.response!);
      }
      return null;
    }
  }

  post(formData, url,
      {auth = false,
      multiPart = false,
      nonFormContent = false,
      isProgressShow = false,
      noCloseLoading = false,
      fullUrl, }) async {
    print('Api Post, url $url');

    if (isProgressShow == false) {
      showLoading();
    }

    try {
      dynamic response = await Dio().post(fullUrl ?? apiUrl + url,
          data: formData,
          options: Options(
            method: "POST",
            contentType: multiPart == true
                ? 'multipart/form-data'
                : "application/x-www-form-urlencoded",
            headers: {
              "Connection": "keep-alive",
              "accept": "application/json",
              if (auth == false) "Authorization": "Bearer ${sp.read('token')}"
            },
          ));
      print("Post Function Call");
      if (isProgressShow == false) {
        if (noCloseLoading == false) {
          BotToast.closeAllLoading();
        }
      }
      print(apiUrl + url);
      return response;
    } on DioException catch (e) {
      print("Error DioException $e");
      if (isProgressShow == false) {
        BotToast.closeAllLoading();
      }

      if (e.type == DioExceptionType.unknown) {
        BotToast.showText(text: 'No Internet connection');
      } else {
        if (e.response != null) {
          return returnResponse(e.response!);
        }
        return null;
      }
    }
  }

  dynamic returnResponse(Response? response) {
    BotToast.closeAllLoading();
    if (response != null) {
      switch (response.statusCode) {
        case 200:
          var responseJson = json.decode(response.data.toString());
          print(responseJson);
          return responseJson;
        case 400:
          BotToast.showText(
              text: response.data["message"] ??
                  response.data['data'].values.toList().asMap().map(
                      (key, value) => MapEntry(key,
                          {BotToast.showText(text: value[0].toString())})));
          return response;
        case 401:
          if (response.requestOptions.path.contains("login")) {
            BotToast.showText(
                text: response.data["message"] ??
                    response.data['data'].values.toList().asMap().map(
                        (key, value) => MapEntry(key,
                            {BotToast.showText(text: value[0].toString())})));
          } else {
            if (count == 0) {
              count = 1;
              Future.delayed(Duration(seconds: 3), () {
                count = 0;
              });
              BotToast.showText(text: "Your session has been expired");
              Api.singleton.sp.erase();
              getx.Get.offAllNamed(Routes.loginScreen);
            }
          }

          return response;
        case 409:
          BotToast.showText(
              text: response.data["message"] ??
                  response.data['data'].values.toList().asMap().map(
                      (key, value) => MapEntry(key,
                          {BotToast.showText(text: value[0].toString())})));
          return response;
        case 410:
          BotToast.showText(
              text: response.data["message"] ??
                  response.data['data'].values.toList().asMap().map(
                      (key, value) => MapEntry(key,
                          {BotToast.showText(text: value[0].toString())})));
          getx.Get.back();
          return response;
        case 404:
          BotToast.showText(
              text: response.data["message"] ??
                  response.data['data'].values.toList().asMap().map(
                      (key, value) => MapEntry(key,
                          {BotToast.showText(text: value[0].toString())})));
          return response;
        case 403:
          BotToast.showText(
              text: response.data["message"] ??
                  response.data['data'].values.toList().asMap().map(
                      (key, value) => MapEntry(key,
                          {BotToast.showText(text: value[0].toString())})));
          return response;
        case 422:
          BotToast.showText(
              text: response.data["message"] ??
                  response.data['data'].values.toList().asMap().map(
                      (key, value) => MapEntry(key,
                          {BotToast.showText(text: value[0].toString())})));
          return response;
        case 420:
          BotToast.showText(
              text: "Your account has been deactivated by the admin");
          Api.singleton.sp.erase();
          getx.Get.offAllNamed(Routes.loginScreen);
          return response;
        case 500:
          BotToast.showText(text: 'Server not responding');
          return response;
        default:
          BotToast.showText(
              text:
                  'Error occurred while Communication with Server with StatusCode : ${response.statusCode}');
          return response;
      }
    }
    BotToast.showText(text: 'Connection Error');
    return null;
  }

  /// Dynamic Company Phone Call helper method
  Future<void> makeCompanyPhoneCall({String? fallbackNumber}) async {
    try {
        dynamic companyId = sp.read('company_id');
      if (companyId == null || companyId.toString().trim().isEmpty) {
        companyId = sp.read('selected_company_id');
      }
      if (companyId == null || companyId.toString().trim().isEmpty) {
        companyId = "1";
      }

      var response = await get('drivers/company-number/${companyId.toString().trim()}');
      if (response != null) {
        var resData = response.data;
        Map<String, dynamic>? dataMap;
        if (resData is Map<String, dynamic>) {
          dataMap = resData;
        } else if (resData is String) {
          dataMap = json.decode(resData);
        }
        if (dataMap != null && (dataMap['status'] == true || dataMap['status'] == 'true')) {
          var data = dataMap['data'];
          String? mobile = data != null ? data['mobile']?.toString() : null;
          if (mobile != null && mobile.trim().isNotEmpty) {
            final Uri url = Uri.parse("tel:${mobile.trim()}");
            if (await canLaunchUrl(url)) {
              await launchUrl(url);
              return;
            }
          }
        }
      }
    } catch (e) {
      print("Error fetching dynamic company phone number: $e");
    }

    // Fallback if API or dynamic fetch fails
    if (fallbackNumber != null && fallbackNumber.trim().isNotEmpty) {
      final Uri url = Uri.parse("tel:${fallbackNumber.trim()}");
      try {
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
        }
      } catch (e) {
        print("Error launching fallback dialer: $e");
      }
    }
  }
}

int count = 0;
