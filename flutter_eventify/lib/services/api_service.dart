import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event.dart';
import '../models/ticket.dart';
import '../utils/constants.dart';

class ApiService {
  ApiService._private();
  static final instance = ApiService._private();

  // baseUrl is chosen dynamically: use ApiConstants.backendBase by default,
  // but when running on the web the Android/emulator host 10.0.2.2 won't work -
  // use localhost instead if that's the case.
  late final String baseUrl = _detectBaseUrl();

  String _detectBaseUrl() {
    final configured = ApiConstants.backendBase;
    if (kIsWeb && configured.contains('10.0.2.2')) {
      // running in browser, replace emulator host with localhost
      return configured.replaceAll('10.0.2.2', 'localhost');
    }
    return configured;
  }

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

  Future<bool> register(String name, String email, String password) async {
    final res = await http.post(Uri.parse('$baseUrl/api/auth/register'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'name': name, 'email': email, 'password': password}));
    return res.statusCode == 201 || res.statusCode == 200;
  }

  Future<bool> verifyOtp(String email, String code) async {
    final res = await http.post(Uri.parse('$baseUrl/api/auth/verify-otp'), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'email': email, 'code': code}));
    return res.statusCode == 200;
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<List<EventModel>> listEvents() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/events'));
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => EventModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      // Log and return empty list so UI can show a friendly message
      if (kDebugMode) print('listEvents error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> purchaseTicket(int eventId, int quantity) async {
    final headers = await _authHeaders();
    headers['Content-Type'] = 'application/json';
    final res = await http.post(Uri.parse('$baseUrl/api/tickets/purchase'), headers: headers, body: jsonEncode({'event_id': eventId, 'quantity': quantity}));
    return jsonDecode(res.body);
  }

  Future<Map<String, dynamic>?> quickPurchase(int eventId, int quantity) async {
    final headers = await _authHeaders();
    headers['Content-Type'] = 'application/json';
    try {
      final res = await http.post(Uri.parse('$baseUrl/api/tickets/quick-purchase'), headers: headers, body: jsonEncode({'event_id': eventId, 'quantity': quantity}));
      if (res.statusCode == 200) return jsonDecode(res.body);
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> confirmPurchase(String paymentIntentId) async {
    final headers = await _authHeaders();
    headers['Content-Type'] = 'application/json';
    await http.post(Uri.parse('$baseUrl/api/tickets/confirm'), headers: headers, body: jsonEncode({'payment_intent_id': paymentIntentId}));
  }

  Future<List<TicketModel>> listUserTickets() async {
    final headers = await _authHeaders();
    List<TicketModel> combined = [];
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/tickets'), headers: headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        combined = data.map((e) => TicketModel.fromJson(e)).toList();
      }
    } catch (e) {
      if (kDebugMode) print('listUserTickets remote failed: $e');
      // continue and still return local tickets if any
    }

    // merge locally stored quick-book tickets
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('local_tickets');
      if (raw != null) {
        final List data = jsonDecode(raw);
        final locals = data.map((e) => TicketModel.fromJson(e)).toList();
        combined = [...locals, ...combined];
      }
    } catch (e) {
      if (kDebugMode) print('listUserTickets local read failed: $e');
    }

    return combined;
  }

  /// Save a locally-created ticket (quick book) into shared preferences
  Future<void> saveLocalTicket(TicketModel t) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('local_tickets');
    List current = raw == null ? [] : jsonDecode(raw);
    current.insert(0, t.toJson());
    await prefs.setString('local_tickets', jsonEncode(current));
  }

  /// Try to sync locally saved tickets to the server (uses quickPurchase endpoint).
  /// On success removes the synced local tickets. This is safe to call when the
  /// server does not support quickPurchase (it will simply skip those tickets).
  Future<void> syncLocalTickets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('local_tickets');
      if (raw == null) return;
      final List data = jsonDecode(raw);
      if (data.isEmpty) return;

      final token = await getToken();
      if (token == null) return; // not logged in

      final headers = { 'Content-Type': 'application/json', 'Authorization': 'Bearer $token' };

      List remaining = [];
      for (final item in data) {
        try {
          // If event_id exists locally, attempt to sync to server using that id.
          // We don't store event_id locally, so skip syncing unless client saved event_id.
          // If event_id exists, attempt quickPurchase using that id.
          if (item.containsKey('event_id')) {
            final eid = item['event_id'];
            final res = await http.post(Uri.parse('$baseUrl/api/tickets/quick-purchase'), headers: headers, body: jsonEncode({'event_id': eid, 'quantity': item['quantity'] ?? 1}));
            if (res.statusCode == 200) {
              // synced
              continue;
            }
          }
          // otherwise keep as remaining
          remaining.add(item);
        } catch (e) {
          // on any error keep the ticket locally
          remaining.add(item);
        }
      }

      if (remaining.isEmpty) {
        await prefs.remove('local_tickets');
      } else {
        await prefs.setString('local_tickets', jsonEncode(remaining));
      }
    } catch (e) {
      if (kDebugMode) print('syncLocalTickets failed: $e');
    }
  }
}
