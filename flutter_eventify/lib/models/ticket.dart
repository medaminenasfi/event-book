class TicketModel {
  final int id;
  final int quantity;
  final String status;
  final String? eventTitle;
  final int? eventId;

  TicketModel({required this.id, required this.quantity, required this.status, this.eventTitle, this.eventId});

  factory TicketModel.fromJson(Map<String, dynamic> j) => TicketModel(
        id: j['id'],
        quantity: j['quantity'] ?? 1,
        status: j['status'] ?? 'pending',
        eventTitle: j['title'] ?? j['event_title'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'quantity': quantity,
        'status': status,
        'event_title': eventTitle,
        if (eventId != null) 'event_id': eventId,
      };

  /// Create a ticket for local storage (give it a negative id to avoid conflicts)
  factory TicketModel.local({required int quantity, required String eventTitle, int? eventId}) => TicketModel(id: DateTime.now().millisecondsSinceEpoch * -1, quantity: quantity, status: 'confirmed', eventTitle: eventTitle, eventId: eventId);
}
