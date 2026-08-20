import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HODService {
  //  Backend URL (Ensure this matches your Node.js server IP)
  static const String baseUrl = "http://10.20.51.188:5000/api/hod";

  // Private helper to get Token-protected Headers
  static Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('token');
    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  // 1. 🎫 GET ALL TICKETS (Department Specific)
  // Backend endpoint: router.get('/tickets', ...)
  static Future<Map<String, dynamic>> getAllTickets() async {
    try {
      final headers = await _getAuthHeaders();
      final response =
          await http.get(Uri.parse("$baseUrl/tickets"), headers: headers);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          "success": false,
          "message": "Server Error: ${response.statusCode}"
        };
      }
    } catch (e) {
      return {"success": false, "message": "Network connectivity issue: $e"};
    }
  }

  // 2. 👷 GET WORKERS LIST (Assignment Dropdown)
  // Backend endpoint: router.get('/workers', ...)
  static Future<Map<String, dynamic>> getWorkersList() async {
    try {
      final headers = await _getAuthHeaders();
      final response =
          await http.get(Uri.parse("$baseUrl/workers"), headers: headers);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {"success": false, "message": "Failed to fetch workers list"};
      }
    } catch (e) {
      return {"success": false, "message": "Fetch error: $e"};
    }
  }

  // 3. 🔄 UPDATE TICKET (Assign Worker & Manage Status)
  // Backend endpoint: router.put('/update-ticket', ...)
  static Future<Map<String, dynamic>> updateTicketStatus(
      {required int ticketId,
      int? workerId,
      required String status,
      required String remarks}) async {
    try {
      final headers = await _getAuthHeaders();
      final body = jsonEncode({
        "ticketId": ticketId,
        "workerId": workerId,
        "status": status,
        "remarks": remarks
      });

      final response = await http.put(
        Uri.parse("$baseUrl/update-ticket"),
        headers: headers,
        body: body,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Update transaction failed: $e"};
    }
  }

  // 4. 📊 GET DASHBOARD STATS (For Analytics)
  // Backend endpoint: router.get('/stats', ...)
  static Future<Map<String, dynamic>> getDepartmentStats() async {
    try {
      final headers = await _getAuthHeaders();
      final response =
          await http.get(Uri.parse("$baseUrl/stats"), headers: headers);
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": "Stats sync error: $e"};
    }
  }

  //Reviews API
  static Future<Map<String, dynamic>> getReviews() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse("$baseUrl/reviews"),
        headers: headers,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

// add worker API
  static Future<Map<String, dynamic>> addWorker({
    required String workerId,
    required String name,
    required String phone,
  }) async {
    try {
      final headers = await _getAuthHeaders();

      final body = jsonEncode({
        "worker_id": workerId,
        "name": name,
        "phone": phone,
      });

      final response = await http.post(
        Uri.parse("$baseUrl/add-worker"),
        headers: headers,
        body: body,
      );

      return jsonDecode(response.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

//get profile for settings
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final headers = await _getAuthHeaders();
      final res =
          await http.get(Uri.parse("$baseUrl/profile"), headers: headers);
      return jsonDecode(res.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> changePassword(String newPassword) async {
    try {
      final headers = await _getAuthHeaders();

      final res = await http.put(
        Uri.parse("$baseUrl/change-password"),
        headers: headers,
        body: jsonEncode({"newPassword": newPassword}),
      );

      return jsonDecode(res.body);
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }
}
