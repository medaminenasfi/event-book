class TicketModel {
  final int id;
  final int quantity;
  final String status;
  final String? eventTitle;

  TicketModel({required this.id, required this.quantity, required this.status, this.eventTitle});

  factory TicketModel.fromJson(Map<String, dynamic> j) => TicketModel(id: j['id'], quantity: j['quantity'] ?? 1, status: j['status'] ?? 'pending', eventTitle: j['title'] ?? j['event_title']);
}
