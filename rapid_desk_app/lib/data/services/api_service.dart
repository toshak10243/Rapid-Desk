import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  //  BASE CONFIG
  static const String baseUrl = "http://10.20.51.188:5000/api";
  //. YE VARIABLE PURI APP MEIN LOCATION YAAD RAKHEGA
  static String? scannedLocationName;

  // 🔹 DYNAMIC HEADERS
  static Map<String, String> _headers({String? token}) {
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  //  GET SAVED TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ==========================
  // 📁 CATEGORIES & HOD
  // ==========================

  static Future<List<dynamic>> getCategories() async {
    try {
      final response =
          await http.get(Uri.parse("$baseUrl/categories"), headers: _headers());
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) return data['data'];
      throw data['message'] ?? "Error";
    } catch (e) {
      print("CAT ERROR: $e");
      throw Exception("Failed to load categories");
    }
  }

  static Future<List<dynamic>> getSubCategories(int categoryId) async {
    try {
      final response = await http.get(
          Uri.parse("$baseUrl/categories/$categoryId/subcategories"),
          headers: _headers());
      final data = jsonDecode(response.body);
      if (data['success']) return data['data'];
      return [];
    } catch (e) {
      print("SUB_CAT ERROR: $e");
      return [];
    }
  }

  static Future<Map<String, dynamic>> getHod(int categoryId) async {
    try {
      final response = await http.get(
          Uri.parse("$baseUrl/categories/$categoryId/hod"),
          headers: _headers());
      final data = jsonDecode(response.body);
      return data['success'] ? data['data'] : {};
    } catch (e) {
      return {};
    }
  }

  //  2. SCAN TOKEN VERIFY KARNE KA FUNCTION
  static Future<Map<String, dynamic>> verifyQRToken(String token) async {
    try {
      final savedToken = await getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/admin/scan/$token"),
        headers: _headers(token: savedToken),
      );

      // Ye print zaroor rakhna debugging ke liye
      print("LOG: Full API Response: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        // ✅ Backend se 'location' key aa rahi hai, wahi use kar rahe hain
        scannedLocationName = data['location']?.toString();

        print("📍 Memory Updated: $scannedLocationName");
        return data;
      } else {
        print("❌ QR Verification Failed: ${data['message']}");
        return {
          "success": false,
          "message": data["message"] ?? "Invalid QR Code"
        };
      }
    } catch (e) {
      print(" API Error: $e");
      return {"success": false, "message": "Connection error"};
    }
  }

  // ==========================
  // 🎟️ TICKET MANAGEMENT (Multipart)
  // ==========================

  static Future<Map<String, dynamic>> createTicket({
    required int categoryId,
    required int subcategoryId,
    required String description,
    File? image,
    File? video,
    File? audio,
  }) async {
    try {
      final token = await getToken();
      var uri = Uri.parse("$baseUrl/tickets/create");

      // Multi-part request initialize
      var request = http.MultipartRequest('POST', uri);

      request.headers.addAll({
        "Accept": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      });

      // Standard Fields
      request.fields['category_id'] = categoryId.toString();
      request.fields['subcategory_id'] = subcategoryId.toString();
      request.fields['description'] = description;

      //  AUTO-INJECT SCANNED LOCATION
      // Agar user ne scan kiya hai toh 'scannedLocationName' null nahi hoga
      if (scannedLocationName != null) {
        request.fields['scanned_location'] = scannedLocationName!;
        print("📍 Attaching Location: $scannedLocationName");
      } else {
        request.fields['scanned_location'] = "Direct Entry";
      }

      // Add Media Files
      if (image != null && await image.exists()) {
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));
      }
      if (video != null && await video.exists()) {
        request.files
            .add(await http.MultipartFile.fromPath('video', video.path));
      }
      if (audio != null && await audio.exists()) {
        request.files
            .add(await http.MultipartFile.fromPath('audio', audio.path));
      }

      print("🚀 Sending Ticket with Location to Backend...");
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("📩 Backend Response: ${response.body}");

      print("📩 RAW RESPONSE: ${response.body}");

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");

      if (response.body.startsWith("<!DOCTYPE html") ||
          response.body.startsWith("<html")) {
        return {
          "success": false,
          "message": "Server upload error. Video may be too large."
        };
      }

      final result = jsonDecode(response.body);

      // ✅ Ticket create hone ke baad memory clear kar do
      // Taaki next time fresh location scan ho sake
      if (response.statusCode == 200 || response.statusCode == 201) {
        scannedLocationName = null;
      }

      return result;
    } catch (e) {
      print("CREATE TICKET ERROR: $e");
      return {"success": false, "message": "Failed to send data: $e"};
    }
  }

  static Future<List<dynamic>> getUserTickets() async {
    try {
      final token = await getToken();
      final url = Uri.parse("$baseUrl/tickets/my-tickets");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("📡 API Status: ${response.statusCode}");
      print(
          "📩 API Body: ${response.body}"); // 👈 Ye print check karna console mein

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        return data['data'] ?? [];
      }
      return [];
    } catch (e) {
      print(" Flutter Fetch Error: $e");
      return [];
    }
  }

  static Future<dynamic> getPendingRating() async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/tickets/pending-rating"),
        headers: _headers(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data']; // ek ticket ya null
      }

      return null;
    } catch (e) {
      print("PENDING RATING ERROR: $e");
      return null;
    }
  }

  static Future<bool> submitRating(
      int ticketId, int rating, String feedback) async {
    try {
      final token = await getToken();

      final response = await http.post(
        Uri.parse("$baseUrl/tickets/submit-rating"),
        headers: _headers(token: token),
        body: jsonEncode({
          "ticketId": ticketId,
          "rating": rating,
          "feedback": feedback,
        }),
      );

      final data = jsonDecode(response.body);

      return response.statusCode == 200 && data['success'];
    } catch (e) {
      print("SUBMIT RATING ERROR: $e");
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final token = await getToken();

      print("🔑 TOKEN: $token");

      final response = await http.get(
        Uri.parse("$baseUrl/auth/profile"),
        headers: _headers(token: token),
      );

      print("📡 STATUS: ${response.statusCode}");
      print("📩 BODY: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return data['data'];
      }

      print("❌ API FAILED: ${data['message']}");
      return null;
    } catch (e) {
      print(" PROFILE ERROR: $e");
      return null;
    }
  }

  static Future<bool> changePassword(String newPassword) async {
    try {
      final token = await getToken();

      final response = await http.post(
        Uri.parse("$baseUrl/auth/change-password"),
        headers: _headers(token: token),
        body: jsonEncode({
          "newPassword": newPassword,
        }),
      );

      final data = jsonDecode(response.body);

      return data['success'] == true;
    } catch (e) {
      print("CHANGE PASSWORD ERROR: $e");
      return false;
    }
  }

  //get all pending reviews
  static Future<List<dynamic>> getAllPendingReviews() async {
    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse("$baseUrl/tickets/pending-reviews"),
        headers: _headers(token: token),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data'] ?? [];
      }

      return [];
    } catch (e) {
      print("PENDING REVIEWS ERROR: $e");
      return [];
    }
  }
}
