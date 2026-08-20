import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';

/**
 * API SERVICE 
 * Handles all backend communication
 */
class ApiService {
  ///  BASE URL (Local / Live switch easy)
  static const String baseUrl = "http://10.20.51.188:5000/api";

  // ==========================
  // 🔐 LOGIN API
  // ==========================
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();

      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/login"),
            headers: {
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "username": username,
              "password": password,
              "fcm_token": fcmToken,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data;
      } else {
        return {"success": false, "message": data["message"] ?? "Login failed"};
      }
    } on SocketException {
      return {"success": false, "message": "No internet connection"};
    } on HttpException {
      return {"success": false, "message": "Server not reachable"};
    } on FormatException {
      return {"success": false, "message": "Bad response format"};
    } on TimeoutException {
      return {"success": false, "message": "Request timeout. Please try again"};
    } catch (e) {
      return {"success": false, "message": "Unexpected error occurred"};
    }
  }

  // ==========================
  // 📝 SIGNUP API
  // ==========================
  static Future<Map<String, dynamic>> signup({
    required String username,
    required String email,
    required String phone,
    required String password,
    String? fullName,
    String? department,
    String? designation,
    String? floorNumber,
    String? cabinNumber,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/signup"),
            headers: {
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "username": username,
              "email": email,
              "phone": phone,
              "password": password,
              "full_name": fullName,
              "department": department,
              "designation": designation,
              "floor_number": floorNumber,
              "cabin_number": cabinNumber,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        return data;
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Signup failed"
        };
      }
    } on SocketException {
      return {"success": false, "message": "No internet connection"};
    } on TimeoutException {
      return {"success": false, "message": "Request timeout"};
    } catch (e) {
      return {"success": false, "message": "Something went wrong"};
    }
  }

  // ==========================
  // 📩 SEND RESET OTP
  // ==========================
  static Future<Map<String, dynamic>> sendResetOtp(String email) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/send-reset-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Network error"};
    }
  }

  // ==========================
  // 🔢 VERIFY OTP
  // ==========================
  static Future<Map<String, dynamic>> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/verify-reset-otp"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "email": email,
              "otp": otp,
            }),
          )
          .timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Network error"};
    }
  }

  static Future<Map<String, dynamic>> sendSignupOtp(String email) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/send-signup-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Network error"};
    }
  }

  // ==========================
  // 🔑 RESET PASSWORD
  // ==========================
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/reset-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email,
          "password": password,
        }),
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Network error"};
    }
  }

  // ==========================
// 🔐 VERIFY SIGNUP OTP (NEW)
// ==========================
  static Future<Map<String, dynamic>> verifySignupOtp({
    required String email,
    required String otp,
    required String username,
    required String phone,
    required String password,
    String? fullName,
    String? department,
    String? designation,
    String? floorNumber,
    String? cabinNumber,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse("$baseUrl/auth/verify-signup-otp"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "email": email,
              "otp": otp,
              "username": username,
              "phone": phone,
              "password": password,
              "full_name": fullName,
              "department": department,
              "designation": designation,
              "floor_number": floorNumber,
              "cabin_number": cabinNumber,
            }),
          )
          .timeout(const Duration(seconds: 10));

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Network error"};
    }
  }

  static Future<Map<String, dynamic>> verifySignupOtpMultipart({
    required String email,
    required String otp,
    required String username,
    required String phone,
    required String password,
    required String fullName,
    String? department,
    String? designation,
    String? floorNumber,
    String? cabinNumber,
    File? profileImage,
  }) async {
    try {
      //  TUMHARA ORIGINAL URL RAKHA HAI
      var uri = Uri.parse('$baseUrl/auth/verify-signup-otp');
      var request = http.MultipartRequest('POST', uri);

      // 1. Send text data
      request.fields['email'] = email;
      request.fields['otp'] = otp;
      request.fields['username'] = username;
      request.fields['phone'] = phone;
      request.fields['password'] = password;
      request.fields['full_name'] = fullName;

      if (department != null && department.isNotEmpty)
        request.fields['department'] = department;
      if (designation != null && designation.isNotEmpty)
        request.fields['designation'] = designation;
      if (floorNumber != null && floorNumber.isNotEmpty)
        request.fields['floor_number'] = floorNumber;
      if (cabinNumber != null && cabinNumber.isNotEmpty)
        request.fields['cabin_number'] = cabinNumber;

      // 2. Send Image File properly
      if (profileImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile_image',
            profileImage.path,
          ),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      //  YE LINE ERROR BATA DEGI CONSOLE MEIN
      print("Backend Response: ${response.statusCode} - ${response.body}");

      var responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        return {'success': true, 'message': responseData['message']};
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? "Upload failed on server"
        };
      }
    } catch (e) {
      print("API Error: $e");
      return {
        'success': false,
        'message': "Check your internet or server connection"
      };
    }
  }
}
