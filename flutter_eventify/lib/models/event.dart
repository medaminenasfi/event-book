class EventModel {
  final int? id;
  final String title;
  final String? description;
  final String? imageUrl;
  final double price;
  final String? startTime;

  EventModel({this.id, required this.title, this.description, this.imageUrl, required this.price, this.startTime});

  factory EventModel.fromJson(Map<String, dynamic> j) => EventModel(
        id: j['id'],
        title: j['title'] ?? '',
        description: j['description'],
        imageUrl: j['image_url'] ?? j['imageUrl'] ?? null,
        price: (j['price'] ?? 0).toDouble(),
        startTime: j['start_time'] ?? j['startTime'] ?? null,
      );
}
