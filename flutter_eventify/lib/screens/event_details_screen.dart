import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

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
      final resp = await ApiService.instance.purchaseTicket(widget.event.id!, 1);
      final clientSecret = resp['client_secret'];

      // Initialize payment sheet
      await Stripe.instance.initPaymentSheet(paymentSheetParameters: SetupPaymentSheetParameters(paymentIntentClientSecret: clientSecret, merchantDisplayName: 'Eventify'));

      await Stripe.instance.presentPaymentSheet();

      // After successful payment, confirm with backend
      await ApiService.instance.confirmPurchase(resp['ticket']['payment_intent_id']);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment successful')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Payment failed: $e')));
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
            if (e.imageUrl != null) Image.network(e.imageUrl!),
            SizedBox(height: 12),
            Text(e.title, style: Theme.of(context).textTheme.headlineSmall),
            SizedBox(height: 8),
            Text(e.startTime ?? ''),
            SizedBox(height: 8),
            Text(e.description ?? ''),
            SizedBox(height: 12),
            Text(e.price == 0 ? 'Free' : '\$${e.price}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loading ? null : _book,
              icon: _loading ? CircularProgressIndicator.adaptive() : Icon(Icons.payment),
              label: Text(_loading ? 'Processing...' : 'Book Ticket'),
            )
          ],
        ),
      ),
    );
  }
}
