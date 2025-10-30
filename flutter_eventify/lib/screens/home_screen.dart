import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/event.dart';
import 'event_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleLocale;
  HomeScreen({required this.onToggleLocale});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<EventModel> _events = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() => _loading = true);
    final events = await ApiService.instance.listEvents();
    setState(() {
      _events = events;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayed = _query.isEmpty ? _events : _events.where((e) => e.title.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Eventify'),
        actions: [
          IconButton(onPressed: widget.onToggleLocale, icon: Icon(Icons.language)),
          IconButton(onPressed: () => Navigator.pushNamed(context, '/profile'), icon: Icon(Icons.person)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search events'),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadEvents,
                    child: ListView.builder(
                      itemCount: displayed.length,
                      itemBuilder: (ctx, i) {
                        final e = displayed[i];
                        return ListTile(
                          leading: e.imageUrl != null ? Image.network(e.imageUrl!, width: 60, height: 60, fit: BoxFit.cover) : null,
                          title: Text(e.title),
                          subtitle: Text(e.startTime ?? ''),
                          trailing: Text(e.price == 0 ? 'Free' : '\$${e.price}'),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailsScreen(event: e))),
                        );
                      },
                    ),
                  ),
          )
        ],
      ),
    );
  }
}

// Local import for details to avoid circular import issues when building patch
