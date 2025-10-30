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
  String _name = '';
  List<TicketModel> _tickets = [];
  bool _loading = true;
  bool _editing = false;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _email = prefs.getString('user_email') ?? '';
      _name = prefs.getString('user_name') ?? '';
      _nameCtrl.text = _name;
      _emailCtrl.text = _email;
    });
    _tickets = await ApiService.instance.listUserTickets();
    setState(() => _loading = false);
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', _nameCtrl.text.trim());
    await prefs.setString('user_email', _emailCtrl.text.trim());
    setState(() {
      _name = _nameCtrl.text.trim();
      _email = _emailCtrl.text.trim();
      _editing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Profile updated')));
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user_email');
    // keep local tickets but clear user info
    await prefs.remove('user_name');
    Navigator.of(context).pushReplacementNamed('/login');
  }

  Future<void> _confirmLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Confirm logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text('Logout')),
        ],
      ),
    );
    if (confirm == true) {
      await _logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile'), actions: [
        IconButton(
          tooltip: 'Logout',
          icon: Icon(Icons.logout),
          onPressed: () => _confirmLogout(),
        )
      ]),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(child: Icon(Icons.person)),
                              SizedBox(width: 12),
                              Expanded(
                                child: _editing
                                    ? Column(
                                        children: [
                                          TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Name')),
                                          SizedBox(height: 8),
                                          TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email')),
                                        ],
                                      )
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(_name.isNotEmpty ? _name : 'No name', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                          SizedBox(height: 4),
                                          Text(_email, style: TextStyle(color: Colors.grey[700])),
                                        ],
                                      ),
                              ),
                              _editing
                                  ? Row(
                                      children: [
                                        ElevatedButton(onPressed: _saveProfile, child: Text('Save')),
                                        SizedBox(width: 8),
                                        OutlinedButton(onPressed: () => setState(() => _editing = false), child: Text('Cancel')),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        OutlinedButton(onPressed: () => Navigator.pushNamed(context, '/'), child: Text('Browse')),
                                        SizedBox(height: 6),
                                        TextButton(onPressed: () => _confirmLogout(), child: Text('Logout', style: TextStyle(color: Colors.red)))
                                      ],
                                    )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('Your Tickets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 8),
                  Expanded(
                    child: _tickets.isEmpty
                        ? Center(child: Text('No tickets yet — book an event to get started'))
                        : ListView.builder(
                            itemCount: _tickets.length,
                            itemBuilder: (ctx, i) {
                              final t = _tickets[i];
                              return Card(
                                child: ListTile(
                                  leading: Icon(Icons.confirmation_num),
                                  title: Text(t.eventTitle ?? 'Ticket'),
                                  subtitle: Text('Qty: ${t.quantity} • ${t.status}'),
                                  trailing: Text(t.eventId != null ? 'Event #${t.eventId}' : ''),
                                ),
                              );
                            },
                          ),
                  )
                ],
              ),
            ),
    );
  }
}
