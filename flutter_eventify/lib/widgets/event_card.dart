import 'package:flutter/material.dart';
import '../models/event.dart';

class EventCard extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;

  const EventCard({Key? key, required this.event, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              if (event.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(event.imageUrl!, width: 96, height: 72, fit: BoxFit.cover),
                )
              else
                Container(
                  width: 96,
                  height: 72,
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                  child: Icon(Icons.event, size: 36, color: Colors.grey[600]),
                ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    SizedBox(height: 6),
                    Text(event.startTime ?? '', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Chip(
                          label: Text(event.price == 0 ? 'Free' : '\$${event.price.toStringAsFixed(2)}'),
                          backgroundColor: event.price == 0 ? Colors.green[50] : Colors.indigo[50],
                        ),
                        Spacer(),
                        Icon(Icons.chevron_right, color: Colors.grey[400])
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
