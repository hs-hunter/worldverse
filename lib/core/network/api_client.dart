import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'network_exceptions.dart';

/// Shared HTTP client for every data source in the app.
///
/// Responsibilities:
/// - Applies a request timeout so a slow API never freezes the UI.
/// - Retries once on transient network failures.
/// - Normalizes errors into [ApiException] subtypes.
/// - Decodes JSON centrally so data sources stay focused on mapping.
class ApiClient {
  final http.Client _client;
  final Duration timeout;

  ApiClient({http.Client? client, this.timeout = const Duration(seconds: 15)})
      : _client = client ?? http.Client();

  Future<dynamic> getJson(
    Uri url, {
    Map<String, String>? headers,
    int retries = 1,
  }) async {
    int attempt = 0;
    while (true) {
      try {
        final response = await _client
            .get(url, headers: {'Accept': 'application/json', ...?headers})
            .timeout(timeout);

        if (response.statusCode >= 200 && response.statusCode < 300) {
          if (response.body.isEmpty) return null;
          return jsonDecode(utf8.decode(response.bodyBytes));
        }

        throw ApiException(
          'Request failed (${response.statusCode}) for ${url.host}',
          statusCode: response.statusCode,
        );
      } on SocketException {
        if (attempt < retries) {
          attempt++;
          await Future.delayed(const Duration(milliseconds: 600));
          continue;
        }
        throw const NoInternetException();
      } on HttpException {
        throw const NoInternetException();
      } on FormatException {
        throw const ApiException('Received malformed data from the server.');
      } catch (e) {
        if (e is ApiException) rethrow;
        if (attempt < retries) {
          attempt++;
          await Future.delayed(const Duration(milliseconds: 600));
          continue;
        }
        throw const TimeoutExceptionCustom();
      }
    }
  }
}
