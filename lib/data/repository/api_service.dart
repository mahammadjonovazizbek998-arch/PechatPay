import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:pechat_pay/logon/login/login_cubit.dart';

import '../get_it/get_it.dart';

class ApiService {
  final String url = "https://pechatpay.com/api";

  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 100,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  Future<Map<String, String>> _headers({bool withAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final token = sl<LoginCubit>().state.token!.token;

      if (token != "") {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Multipart (matn + fayl) so'rov, POST yoki PATCH uchun
  Future<http.Response> _sendMultipart(
    String method,
    Uri uri, {
    required Map<String, String> fields,
    File? file,
    String fileField = 'avatar',
    bool withAuth = true,
  }) async {
    final stopwatch = Stopwatch()..start();
    _logger.i(
      "🌐 [$method MULTIPART] ${uri.toString()}\n"
      "Fields: $fields\n"
      "File: ${file?.path}",
    );
    try {
      final headers = await _headers(withAuth: withAuth);
      // Multipart o'zi boundary bilan Content-Type qo'yadi
      headers.remove('Content-Type');

      final request = http.MultipartRequest(method, uri)
        ..headers.addAll(headers)
        ..fields.addAll(fields);

      if (file != null) {
        request.files.add(
          await http.MultipartFile.fromPath(fileField, file.path),
        );
      }

      final streamed = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamed);
      stopwatch.stop();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _logger.d(
          "📥 [MULTIPART SUCCESS] ${uri.path}\n"
          "Status: ${response.statusCode} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\n"
          "Body: ${response.body}",
        );
      } else {
        _logger.w(
          "⚠️ [MULTIPART WARNING] ${uri.path}\n"
          "Status: ${response.statusCode} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\n"
          "Body: ${response.body}",
        );
      }
      return response;
    } catch (e) {
      stopwatch.stop();
      _logger.e(
        "❌ [MULTIPART ERROR] ${uri.path} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\nError: $e",
      );
      rethrow;
    }
  }

  // Helper for GET requests with logging
  Future<http.Response> _get(Uri uri, {bool withAuth = true}) async {
    final stopwatch = Stopwatch()..start();
    _logger.i("🌐 [GET REQUEST] ${uri.toString()}");
    try {
      final headers = await _headers(withAuth: withAuth);
      final response = await http.get(uri, headers: headers);
      stopwatch.stop();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _logger.d(
          "📥 [GET SUCCESS] ${uri.path}\n"
          "Status: ${response.statusCode} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\n"
          "Body: ${response.body}",
        );
      } else {
        _logger.w(
          "⚠️ [GET WARNING] ${uri.path}\n"
          "Status: ${response.statusCode} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\n"
          "Body: ${response.body}",
        );
      }
      return response;
    } catch (e) {
      stopwatch.stop();
      _logger.e(
        "❌ [GET ERROR] ${uri.path} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\nError: $e",
      );
      rethrow;
    }
  }

  // Helper for POST requests with logging
  Future<http.Response> _post(
      Uri uri, {
        Object? body,
        bool withAuth = true,
      }) async {
    final stopwatch = Stopwatch()..start();
    _logger.i("🌐 [POST REQUEST] ${uri.toString()}\nPayload: $body");
    try {
      final headers = await _headers(withAuth: withAuth);
      final response = await http.post(uri, headers: headers, body: body);
      stopwatch.stop();

      final String bodyText = response.body;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _logger.d(
          "📥 [POST SUCCESS] ${uri.path}\n"
              "Status: ${response.statusCode} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms",
        );
        // Uzun Body ni bo'lib to'liq konsolga chiqaramiz:
        debugPrint("Body: $bodyText", wrapWidth: 1024);
      } else {
        _logger.w(
          "⚠️ [POST WARNING] ${uri.path}\n"
              "Status: ${response.statusCode} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms",
        );
        debugPrint("Body: $bodyText", wrapWidth: 1024);
      }
      return response;
    } catch (e) {
      stopwatch.stop();
      _logger.e(
        "❌ [POST ERROR] ${uri.path} | ⏱ Vaqt: ${stopwatch.elapsedMilliseconds}ms\nError: $e",
      );
      rethrow;
    }
  }
  //Sin In funksiya
  Future<http.Response> sinIn(
    String phone,
    String password,
    String androidInfo,
  ) async {
    final Uri uri = Uri.parse("$url/auth/login");
    return _post(
      uri,
      withAuth: false,
      body: jsonEncode({
        "phone": phone,
        "password": password,
        "device_name": androidInfo,
      }),
    );
  }

  //profil malumotlari
  Future<http.Response> authMe() async {
    final Uri uri = Uri.parse("$url/auth/me");
    return _get(uri, withAuth: true);
  }

  //itzimda chqish
  Future<http.Response> logout() async {
    final Uri uri = Uri.parse("$url/auth/logout");
    return _post(uri, withAuth: true);
  }

  Future<http.Response> meUpdate(
    String name,
    String phone,
    String currentPassword,
    String password,
    String passwordConfirmation,
    String stampPrice,
    String stampPauseHurs,
    String shift1Start,
    String shift1End,
    String shift2Start,
    String shift2End,
  ) async {
    final Uri uri = Uri.parse("$url/auth/me");
    final Map<String, dynamic> body = {
      "name": name,
      "phone": phone,
      "stamp_price": stampPrice,
      "stamp_pause_hours": stampPauseHurs,
      "shift_1_start": shift1Start,
      "shift_1_end": shift1End,
      "shift_2_start": shift2Start,
      "shift_2_end": shift2End,
      if (password.isNotEmpty) ...{
        "current_password": currentPassword,
        "password": password,
        "password_confirmation": passwordConfirmation,
      },
    };
    return _post(uri, withAuth: true, body: jsonEncode(body));
  }

  Future<http.Response> filiallPage() async {
    final Uri uri = Uri.parse("$url/store");
    return _get(uri, withAuth: true);
  }

  Future<http.Response> filiallUpdate(
    String name,
    String phone,
    String? currentPassword,
    String password,
    String passwordConfirmation,
    String stampPrice,
    String stampPauseHurs,
    String shift1Start,
    String shift1End,
    String shift2Start,
    String shift2End,
    int? id,
  ) async {
    final Uri uri = Uri.parse(id != null ? "$url/store/$id" : "$url/store");
    final Map<String, dynamic> body = {
      "name": name,
      "phone": phone,
      "stamp_price": stampPrice,
      "stamp_pause_hours": stampPauseHurs,
      "shift_1_start": shift1Start,
      "shift_1_end": shift1End,
      "shift_2_start": shift2Start,
      "shift_2_end": shift2End,
      if (password.isNotEmpty) ...{
        if (currentPassword != null && currentPassword.isNotEmpty)
          "current_password": currentPassword,
        "password": password,
        "password_confirmation": passwordConfirmation,
      },
    };
    return _post(uri, withAuth: true, body: jsonEncode(body));
  }

  Future<http.Response> noActiveDriver(int day, int page) async {
    final Uri uri = Uri.parse("$url/drivers/noactive?page=$page");
    return _post(uri, withAuth: true, body: jsonEncode({"days": day}));
  }

  Future<http.Response> historyHomePage(int page) async {
    final Uri uri = Uri.parse("$url/drivers/recent-activity?page=$page");
    return _get(uri, withAuth: true);
  }

  Future<http.Response> searchHome(int page, String query) async {
    final Uri uri = Uri.parse("$url/drivers/search?page=$page");
    return _post(uri, withAuth: true, body: jsonEncode({"query": query}));
  }

  Future<http.Response> show(int id) async {
    final Uri uri = Uri.parse("$url/drivers/$id");
    return _get(uri, withAuth: true);
  }

  Future<http.Response> qrShow(int id, String carNumber) {
    final Uri uri = Uri.parse("$url/v2/drivers/qr_show/$id");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({"car_number": carNumber}),
    );
  }

  Future<http.Response> showHistory(int id, int page) async {
    final Uri uri = Uri.parse("$url/drivers/$id/history?page=$page");
    return _get(uri, withAuth: true);
  }
  Future<http.Response> debtsShowHistory(int id, int page) async {
    final Uri uri = Uri.parse("$url/v2/drivers/$id/debts-payments?page=$page");
    return _get(uri, withAuth: true);
  }
  Future<http.Response> pechat(String type, int id, String? carNumber) async {
    final Uri uri = Uri.parse("$url/pechat/$id");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({"type": type, "car_number": ?carNumber}),
    );
  }

  Future<http.Response> pay(int id, int count) async {
    final Uri uri = Uri.parse("$url/pay/$id");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({"count": count.toString()}),
    );
  }

  Future<http.Response> debtsPay(int id, int amount) async {
    final Uri uri = Uri.parse("$url/v2/drivers/$id/debts/pay");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({"amount": amount.toString()}),
    );
  }
  Future<http.Response> debts(int id, int amount,String? note) async {
    final Uri uri = Uri.parse("$url/v2/drivers/$id/debts");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({"amount": amount.toString(),"note":note}),
    );
  }

  Future<http.Response> driverPage(
    String? search,
    String sort,
    List<String> filters,
    int page,
  ) async {
    final Uri uri = Uri.parse("$url/drivers/filters?page=$page");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({"search": ?search, "sort": sort, "filters": filters}),
    );
  }

  Future<http.Response> createUpdateDriver(
    String name,
    String phone,
    String carNumer,
    File? image,
    int? id,
  ) async {
    final bool isEdit = id != null;
    final Uri uri = Uri.parse(
      isEdit ? "$url/v2/drivers/$id" : "$url/v2/drivers/store",
    );

    return _sendMultipart(
      'POST', // har doim POST
      uri,
      withAuth: true,
      fields: {
        if (isEdit) "_method": "POST", // Laravel buni PATCH deb o'qiydi
        "name": name,
        "phone": phone,
        "car_number": carNumer
            .replaceAll(RegExp(r'[^A-Za-z0-9]'), '')
            .toUpperCase(),
      },
      file: image,
      fileField: 'avatar',
    );
  }

  Future<http.Response> dashboard(
    int? id,
    String type,
    String? date,
    String? weekStart,
    String? weekEnd,
    String? month,
    String? year,
  ) async {
    final Uri uri = Uri.parse("$url/dashboard");
    return _post(
      uri,
      withAuth: true,
      body: jsonEncode({
        "branch_id": id ?? "",
        "type": type,
        "date": date ?? "",
        "week_start": weekStart ?? "",
        "week_end": weekEnd ?? "",
        "month": month ?? "",
        "year": year ?? "",
      }),
    );
  }

  Future<http.Response> contact() {
    final Uri uri = Uri.parse("$url/contact");
    return _get(uri, withAuth: true);
  }

  /// avatar_url dagi rasmni yuklab, telefonga saqlaydi. URL null/bo'sh bo'lsa null.
  Future<File?> downloadImage(String avatarUrl) async {
    final Uri uri = Uri.parse(avatarUrl.trim());
    _logger.i("🌐 [IMAGE] $uri");

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        _logger.w("⚠️ [IMAGE] Status: ${response.statusCode}");
        return null;
      }

      final file = File(
        '${Directory.systemTemp.path}/${uri.pathSegments.last}',
      );
      await file.writeAsBytes(response.bodyBytes);

      _logger.d("📥 [IMAGE OK] ${response.bodyBytes.length ~/ 1024} KB");
      return file;
    } catch (e) {
      _logger.e("❌ [IMAGE ERROR] $uri\nError: $e");
      return null;
    }
  }
}
