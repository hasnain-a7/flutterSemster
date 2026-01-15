import 'package:http/http.dart' as http;
import 'dart:convert';
import '../database/local_db.dart';

class AuthController {
  static const String baseUrl =
      "https://saddlebrown-hummingbird-533360.hostingersite.com/api";

  static const Map<String, String> defaultHeaders = {
    "Content-Type": "application/json",
    "Accept": "application/json",
    "User-Agent": "FlutterApp"
  };

  // ---------------- REGISTER ----------------
  static Future<bool> registerUser(String name, String email, String password,
      String contact, String address) async {
    final url = Uri.parse("$baseUrl/register");

    try {
      final response = await http
          .post(
            url,
            headers: defaultHeaders,
            body: jsonEncode({
              "name": name,
              "email": email,
              "password": password,
              "contact_no": contact,
              "address": address,
            }),
          )
          .timeout(const Duration(seconds: 15));

      print("REGISTER STATUS: ${response.statusCode}");
      print("REGISTER BODY: ${response.body}");

      return response.statusCode == 201;
    } catch (e) {
      print("REGISTER ERROR: $e");
      return false;
    }
  }

  // ---------------- LOGIN ----------------
  static Future<bool> loginUser(String email, String password, context) async {
    final url = Uri.parse("$baseUrl/login");

    try {
      final response = await http
          .post(
            url,
            headers: defaultHeaders,
            body: jsonEncode({
              "email": email,
              "password": password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      print("LOGIN STATUS: ${response.statusCode}");
      print("LOGIN BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == true && data["user"] != null) {
          await LocalDatabase.saveUser(data["user"]);
          return true;
        }
      }
    } catch (e) {
      print("LOGIN ERROR: $e");
    }

    return false;
  }

  // ---------------- UPDATE USER ----------------
  static Future<bool> updateUser(
      int userId, Map<String, dynamic> updatedData) async {
    final url = Uri.parse("$baseUrl/user/update");

    try {
      final response = await http
          .put(
            url,
            headers: defaultHeaders,
            body: jsonEncode({
              "id": userId,
              ...updatedData,
            }),
          )
          .timeout(const Duration(seconds: 15));

      print("UPDATE STATUS: ${response.statusCode}");
      print("UPDATE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["user"] != null) {
          await LocalDatabase.updateUser(data["user"]);
          return true;
        }
      }
    } catch (e) {
      print("UPDATE ERROR: $e");
    }

    return false;
  }
}
