// Model class representing a pre-made tour package with USD per-person pricing
class TourPackage {
  // Fields to store tour package details
  String id;
  String title;
  String routeSummary;
  int durationDays;
  double pricePerPerson; // Price in USD ($) for 1 person
  String highlights;
  String imageUrl;

  // Constructor to create a TourPackage object
  TourPackage(
      this.id,
      this.title,
      this.routeSummary,
      this.durationDays,
      this.pricePerPerson,
      this.highlights,
      this.imageUrl,
      );

  // Convert TourPackage object into a Map to save in SQLite database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'routeSummary': routeSummary,
      'durationDays': durationDays,
      'pricePerPerson': pricePerPerson,
      'highlights': highlights,
      'imageUrl': imageUrl,
    };
  }

  // Convert a Map from SQLite database into a TourPackage object
  // Inside TourPackage:
  static TourPackage fromMap(Map<String, Object?> map) {
    return TourPackage(
      map['id'].toString(),
      (map['title'] ?? '').toString(),
      (map['routeSummary'] ?? '').toString(),
      ((map['durationDays'] ?? 1) as num).toInt(),
      ((map['pricePerPerson'] ?? 0.0) as num).toDouble(),
      (map['highlights'] ?? '').toString(),
      (map['imageUrl'] ?? '').toString(),
    );
  }
}