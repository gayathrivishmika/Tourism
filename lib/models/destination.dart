

class Destination {
  // Fields to store destination details
  String id;
  String name;
  String district;
  String category;
  String description;
  String bestSeason;
  String imageUrl;
  double rating;
  double estimatedCost;

  // Constructor to create a Destination object
  Destination(
      this.id,
      this.name,
      this.district,
      this.category,
      this.description,
      this.bestSeason,
      this.imageUrl,
      this.rating,
      this.estimatedCost,
      );

  // Convert Destination object into a Map to save in SQLite database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'district': district,
      'category': category,
      'description': description,
      'bestSeason': bestSeason,
      'imageUrl': imageUrl,
      'rating': rating,
      'estimatedCost': estimatedCost,
    };
  }


  // Inside Destination
  static Destination fromMap(Map<String, Object?> map) {
    return Destination(
      map['id'].toString(),
      (map['name'] ?? '').toString(),
      (map['district'] ?? '').toString(),
      (map['category'] ?? 'General').toString(),
      (map['description'] ?? '').toString(),
      (map['bestSeason'] ?? 'All Year').toString(),
      (map['imageUrl'] ?? '').toString(),
      ((map['rating'] ?? 0.0) as num).toDouble(),
      ((map['estimatedCost'] ?? 0.0) as num).toDouble(),
    );

  }
}
