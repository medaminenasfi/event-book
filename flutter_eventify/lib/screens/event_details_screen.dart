import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../models/ticket.dart';

class EventDetailsScreen extends StatefulWidget {
  final EventModel event;
  EventDetailsScreen({required this.event});

  @override
  _EventDetailsScreenState createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _loading = false;

  Future<void> _book() async {
    setState(() => _loading = true);
    try {
      // require login before booking
      final logged = await ApiService.instance.isLoggedIn();
      if (!logged) {
        setState(() => _loading = false);
        // navigate to login page
        Navigator.of(context).pushNamed('/login');
        return;
      }
      // Try to book on server (quick-purchase) so admin/dashboard sees revenue.
      final resp = await ApiService.instance.quickPurchase(widget.event.id!, 1);
      if (resp != null) {
        // server-side purchased ticket created
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ticket purchased (server)')));
      } else {
        // fallback to local ticket if server call failed
  final ticket = TicketModel.local(quantity: 1, eventTitle: widget.event.title, eventId: widget.event.id);
  await ApiService.instance.saveLocalTicket(ticket);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ticket booked locally — server unavailable')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _quickBookNoPayment() async {
    setState(() => _loading = true);
    try {
      final logged = await ApiService.instance.isLoggedIn();
      if (!logged) {
        setState(() => _loading = false);
        Navigator.of(context).pushNamed('/login');
        return;
      }
  final ticket = TicketModel.local(quantity: 1, eventTitle: widget.event.title, eventId: widget.event.id);
  await ApiService.instance.saveLocalTicket(ticket);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Ticket booked locally — you can complete payment later')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Booking failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    return Scaffold(
      appBar: AppBar(title: Text(e.title)),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (e.imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(e.imageUrl!, height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
            SizedBox(height: 12),
            Text(e.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Row(children: [
              Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
              SizedBox(width: 8),
              Text(e.startTime ?? '', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[700])),
              Spacer(),
              Chip(label: Text(e.price == 0 ? 'Free' : '\$${e.price.toStringAsFixed(2)}')),
            ]),
            SizedBox(height: 12),
            Card(
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text(e.description ?? '', style: Theme.of(context).textTheme.bodyMedium),
              ),
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _loading ? null : _book,
                    icon: _loading ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white))) : Icon(Icons.payment),
                    label: Text(_loading ? 'Processing...' : 'Pay & Book'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loading ? null : _quickBookNoPayment,
                    icon: Icon(Icons.event_available),
                    label: Text('Quick Book'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
