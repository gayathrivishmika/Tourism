// Model class representing a user's selected tour package or planned trip
class Trip {
  // Fields to store booked or planned trip details
  String id;
  String title;
  String destinationName;
  String startDate;
  String endDate;
  int travelersCount;
  double totalCost; // Total cost in USD ($)
  double paidAmount; // Amount paid so far in USD ($)
  String paymentStatus; // 'Pending', 'Half Paid', or 'Fully Paid'
  String notes;
  int isSynced; // 0 = saved offline only, 1 = synced with server

  // Helper to check whether the trip is confirmed via full or half payment
  bool get isConfirmed =>
      paymentStatus == 'Half Paid' || paymentStatus == 'Fully Paid';

  // Helper to check remaining balance
  double get remainingBalance {
    final rem = totalCost - paidAmount;
    return rem > 0 ? rem : 0.0;
  }

  // Constructor to create a Trip object
  Trip(
      this.id,
      this.title,
      this.destinationName,
      this.startDate,
      this.endDate,
      this.travelersCount,
      this.totalCost,
      this.notes,
      this.isSynced, {
        this.paidAmount = 0.0,
        this.paymentStatus = 'Pending',
      });

  // Convert Trip object into a Map to save in SQLite database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'destinationName': destinationName,
      'startDate': startDate,
      'endDate': endDate,
      'travelersCount': travelersCount,
      'totalCost': totalCost,
      'paidAmount': paidAmount,
      'paymentStatus': paymentStatus,
      'notes': notes,
      'isSynced': isSynced,
    };
  }

  // Convert a Map from SQLite database into a Trip object
  static Trip fromMap(Map<String, Object?> map) {
    return Trip(
      map['id'].toString(),
      (map['title'] ?? '').toString(),
      (map['destinationName'] ?? '').toString(),
      (map['startDate'] ?? '').toString(),
      (map['endDate'] ?? '').toString(),
      ((map['travelersCount'] ?? 1) as num).toInt(),
      ((map['totalCost'] ?? 0.0) as num).toDouble(),
      (map['notes'] ?? '').toString(),
      ((map['isSynced'] ?? 0) as num).toInt(),
      paidAmount: ((map['paidAmount'] ?? 0.0) as num).toDouble(),
      paymentStatus: (map['paymentStatus'] ?? 'Pending').toString(),
    );
  }
}