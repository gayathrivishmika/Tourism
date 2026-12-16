
// packing or preparation checklist item for a trip
class ChecklistItem {
  // Fields to store checklist item details
  String id;
  String tripId;
  String title;
  int isCompleted; // 0 = not completed, 1 = completed

  // Constructor to create a ChecklistItem object
  ChecklistItem(
      this.id,
      this.tripId,
      this.title,
      this.isCompleted,
      );

  // Convert ChecklistItem object into a Map to save in SQLite database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  // Convert a Map from SQLite database into a ChecklistItem object
  static ChecklistItem fromMap(Map<String, Object?> map) {
    return ChecklistItem(
      map['id'].toString(),
      map['tripId'].toString(),
      (map['title'] ?? '').toString(),
      ((map['isCompleted'] ?? 0) as num).toInt(),
    );
  }
}