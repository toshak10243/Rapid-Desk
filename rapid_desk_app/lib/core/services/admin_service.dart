import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminService {
  // 🔗 SERVER CONFIG (Apna IP aur Port check kar lena)
  static const String baseUrl = "http://10.20.51.188:5000/api/admin";

  // 🔍 GLOBAL SEARCH (Advanced Filters ke saath)
  static Future<Map<String, dynamic>> searchTickets({
    String searchTerm = "",
    String status = "",
    String category = "",
    String rating = "",
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      // 🛠️ Build Query Parameters dynamically
      final queryParams = {
        'searchTerm': searchTerm,
        if (status.isNotEmpty) 'status': status,
        if (category.isNotEmpty) 'category': category,
        if (rating.isNotEmpty) 'rating': rating,
        'sort': 'created_at',
        'order': 'DESC',
      };

      final uri = Uri.parse("$baseUrl/search-tickets")
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final decodedData = json.decode(response.body);

      if (response.statusCode == 200 && decodedData['success'] == true) {
        // Direct list bhej rahe hain bina model ke
        return {
          'success': true,
          'data': decodedData['data'], // Ye List<dynamic> hai
        };
      } else {
        return {
          'success': false,
          'message': decodedData['message'] ?? 'Search failed'
        };
      }
    } catch (e) {
      print("Admin Service Error: $e");
      return {'success': false, 'message': 'Network connection failed'};
    }
  }

  // 📋 GET TICKET FULL AUDIT (Single Ticket Detail)
  static Future<Map<String, dynamic>> getTicketDetails(int ticketId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse("$baseUrl/ticket/$ticketId"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final decodedData = json.decode(response.body);

      if (response.statusCode == 200 && decodedData['success'] == true) {
        return {
          'success': true,
          'data': decodedData['data'], // Single Ticket Object (Map)
        };
      } else {
        return {
          'success': false,
          'message': decodedData['message'] ?? 'Failed to load details'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
