import 'dart:developer';

import 'package:dio/dio.dart';

import 'APIConfig.dart';

class APIBaseManager {
  Dio dio = Dio();

  APIBaseManager() {
    dio.interceptors.add(ApiInterceptors());
    dio.options.baseUrl = APIConfig.baseURL;
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers['Content-Type'] = 'application/json';
    dio.options.headers["Authorization"] = APIConfig.authToken;
  }
}

class APIBaseManager2 {
  Dio dio = Dio();

  APIBaseManager2() {
    dio.interceptors.add(ApiInterceptors());
    dio.options.baseUrl = APIConfig.baseURL2;
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers['Content-Type'] = 'application/json';
    dio.options.headers["Authorization"] = APIConfig.authToken;
  }
}

class APIAppManager {
  Dio dio = Dio();

  APIAppManager() {
    dio.interceptors.add(ApiInterceptors());
    dio.options.baseUrl = APIConfig.appURL;
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers['Content-Type'] = 'application/json';
    dio.options.headers["Authorization"] = APIConfig.authToken;
  }
}

class APIsubManager {
  Dio dio = Dio();

  APIsubManager() {
    dio.interceptors.add(ApiInterceptors());
    dio.options.baseUrl = APIConfig.subURL;
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers['Content-Type'] = 'application/json';
    dio.options.headers["Authorization"] = APIConfig.authToken;
  }
}

class APImediManager {
  Dio dio = Dio();

  APImediManager() {
    dio.interceptors.add(ApiInterceptors());
    dio.options.baseUrl = APIConfig.mediaURL;
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers['Content-Type'] = 'application/json';
    dio.options.headers["Authorization"] = APIConfig.authToken;
  }
}

class APIGoogleManager {
  Dio dio = Dio();

  APIGoogleManager() {
    dio.interceptors.add(ApiInterceptors());
    dio.options.baseUrl = "https://maps.googleapis.com/";
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers['Content-Type'] = 'application/json';
  }
}

class ApiInterceptors extends Interceptor {
  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    log(options.uri.toString());
    log(options.data.toString());
    log(options.headers.toString());
    return super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    log("Error");
    log(err.error.toString());
    log("message");
    log(err.message.toString());
    log("resposne");
    log(err.response.toString());
    return handler.reject(DioException(
        error: err,
        requestOptions: err.requestOptions,
        message: err.response.toString()));
    // return super.onError(err, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    log(response.toString());
    return super.onResponse(response, handler);
  }
}
