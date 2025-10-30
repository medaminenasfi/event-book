class EventModel {
  final int? id;
  final String title;
  final String? description;
  final String? imageUrl;
  final double price;
  final String? startTime;

  EventModel({this.id, required this.title, this.description, this.imageUrl, required this.price, this.startTime});

  factory EventModel.fromJson(Map<String, dynamic> j) {
    double parsePrice(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      if (v is String) {
        final cleaned = v.replaceAll(r"$", '').trim();
        return double.tryParse(cleaned) ?? 0.0;
      }
      return 0.0;
    }

    return EventModel(
      id: j['id'],
      title: j['title'] ?? '',
      description: j['description'],
      imageUrl: j['image_url'] ?? j['imageUrl'] ?? null,
      price: parsePrice(j['price']),
      startTime: j['start_time'] ?? j['startTime'] ?? null,
    );
  }
}
