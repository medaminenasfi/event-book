import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event.dart';

class ApiService {
  ApiService._private();
  static final instance = ApiService._private();

  final String baseUrl = 'http://10.0.2.2:4000'; // adjust to your backend host; use emulator host for Android emulator

  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return token != null ? {'Authorization': 'Bearer $token'} : {};
  }

  Future<String?> login(String email, String password) async {
    final res = await http.post(Uri.parse('$baseUrl/api/auth/login'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email, 'password': password}));
    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j['token'];
    }
    return null;
  }

  Future<void> register(String email, String password) async {
    await http.post(Uri.parse('$baseUrl/api/auth/register'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email, 'password': password}));
  }

  Future<bool> verifyOtp(String email, String code) async {
    final res = await http.post(Uri.parse('$baseUrl/api/auth/verify-otp'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email, 'code': code}));
    return res.statusCode == 200;
  }

  Future<List<EventModel>> listEvents() async {
    final res = await http.get(Uri.parse('$baseUrl/api/events'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => EventModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> purchaseTicket(int eventId, int quantity) async {
    final headers = await _authHeaders();
    headers['Content-Type'] = 'application/json';
    final res = await http.post(Uri.parse('$baseUrl/api/tickets/purchase'), headers: headers, body: jsonEncode({'event_id': eventId, 'quantity': quantity}));
    return jsonDecode(res.body);
  }

  Future<void> confirmPurchase(String paymentIntentId) async {
    final headers = await _authHeaders();
    headers['Content-Type'] = 'application/json';
    await http.post(Uri.parse('$baseUrl/api/tickets/confirm'), headers: headers, body: jsonEncode({'payment_intent_id': paymentIntentId}));
  }

  Future<List> listUserTickets() async {
    final headers = await _authHeaders();
    final res = await http.get(Uri.parse('$baseUrl/api/tickets'), headers: headers);
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }
}
