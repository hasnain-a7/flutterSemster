import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String apiKey =
      "AIzaSyCowfZ1_uoRF2SM8bR0lfBp4mDyRJPxRKk";

  static const String apiUrl =
      "https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$apiKey";

  Future<String> generateResponse(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": prompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        print("Status Code: ${response.statusCode}");
        print("Error Body: ${response.body}");
        return "Error fetching response";
      }
    } catch (e) {
      print("Exception: $e");
      return "Failed to connect to API";
    }
  }
}
