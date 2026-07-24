import 'package:http/http.dart' as http;
import 'dart:convert';  // ✅ AJOUTER CET IMPORT

class LoggingInterceptor {
  static Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
    Encoding? encoding,
  }) async {
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📤 POST ${url.toString()}');
    print('📤 Headers: $headers');
    print('📤 Body: $body');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    final response = await http.post(
      url,
      headers: headers,
      body: body,
      encoding: encoding,
    );
    
    print('📥 Status: ${response.statusCode}');
    print('📥 Body: ${response.body}');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    return response;
  }
}