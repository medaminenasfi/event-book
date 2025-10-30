import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/ticket.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _email = '';
  List<TicketModel> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    setState(() => _email = prefs.getString('user_email') ?? '');
    _tickets = await ApiService.instance.listUserTickets();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: _loading ? Center(child: CircularProgressIndicator()) : Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: $_email'),
            SizedBox(height: 12),
            Text('Your Tickets', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(child: ListView.builder(
              itemCount: _tickets.length,
              itemBuilder: (ctx, i) {
                final t = _tickets[i];
                return ListTile(title: Text(t.eventTitle ?? 'Ticket'), subtitle: Text('Qty: ${t.quantity} - ${t.status}'));
              },
            ))
          ],
        ),
      ),
    );
  }
}
