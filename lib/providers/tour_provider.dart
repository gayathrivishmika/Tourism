import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import '../models/destination.dart';
import '../models/tour_package.dart';
import '../models/trip.dart';
import '../models/checklist_item.dart';
import '../services/database_service.dart';
import '../services/api_service.dart';

class TourProvider extends ChangeNotifier {
  // Lists holding data for the UI
  List<Destination> destinations = [];
  List<TourPackage> packages = [];
  List<Trip> trips = [];
  List<ChecklistItem> checklistItems = [];

  bool isLoading = false;
  bool isOnline = true;
  String selectedCategory = 'All';

  // Logged-in user profile state
  String currentUserName = 'Tourist';
  String currentUserEmail = '';

  Uuid uuid = Uuid();

  // Helper counts for My Profile summary
  int get confirmedTripsCount => trips.where((t) => t.isConfirmed).length;
  int get pendingTripsCount => trips.where((t) => !t.isConfirmed).length;

  // Set logged-in user details right after login/register
  void setCurrentUser(String name, String email) {
    currentUserName = name.trim().isNotEmpty ? name.trim() : 'Tourist';
    currentUserEmail = email.trim().toLowerCase();
    notifyListeners();
  }

  // Update user's display name in SQLite and UI
  Future<void> updateProfileName(String newName) async {
    if (currentUserEmail.isNotEmpty && newName.trim().isNotEmpty) {
      await DatabaseService.instance.updateUserName(currentUserEmail, newName);
      currentUserName = newName.trim();
      notifyListeners();
    }
  }

  // Load initial data (checking online API first, falling back to local SQLite)
  Future<void> loadInitialData() async {
    isLoading = true;
    notifyListeners();

    await checkConnection();

    if (isOnline) {
      // Attempt remote API sync
      final remoteDestinations = await ApiService.instance.fetchRemoteDestinations();
      if (remoteDestinations != null && remoteDestinations.isNotEmpty) {
        destinations = remoteDestinations;
      } else {
        destinations = await DatabaseService.instance.getAllDestinations();
      }

      final remotePackages = await ApiService.instance.fetchRemotePackages();
      if (remotePackages != null && remotePackages.isNotEmpty) {
        packages = remotePackages;
      } else {
        packages = await DatabaseService.instance.getAllTourPackages();
      }
    } else {
      // Offline mode: load directly from local SQLite
      destinations = await DatabaseService.instance.getAllDestinations();
      packages = await DatabaseService.instance.getAllTourPackages();
    }

    trips = await DatabaseService.instance.getAllTrips();

    isLoading = false;
    notifyListeners();
  }

  // Check if internet connection is available
  Future<void> checkConnection() async {
    var result = await Connectivity().checkConnectivity();
    isOnline = !result.contains(ConnectivityResult.none);
    notifyListeners();
  }

  // Change selected category filter for destinations
  void setCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  // Return filtered destinations based on selectedCategory
  List<Destination> getFilteredDestinations() {
    if (selectedCategory == 'All') {
      return destinations;
    }
    return destinations
        .where((d) => d.category == selectedCategory)
        .toList();
  }

  // Book or select a pre-made tour package and save it as a Pending Trip in SQLite & API
  Future<void> selectTourPackage(
      TourPackage pkg,
      String startDate,
      String endDate,
      int travelersCount,
      String notes,
      ) async {
    String tripId = uuid.v4();
    double totalPrice = pkg.pricePerPerson * travelersCount;
    int syncedFlag = isOnline ? 1 : 0;

    Trip newTrip = Trip(
      tripId,
      pkg.title,
      pkg.routeSummary,
      startDate,
      endDate,
      travelersCount,
      totalPrice,
      notes,
      syncedFlag,
      paidAmount: 0.0,
      paymentStatus: 'Pending',
    );

    // Save locally in SQLite
    await DatabaseService.instance.insertTrip(newTrip);

    // Sync to backend API if online
    if (isOnline) {
      await ApiService.instance.syncTripToServer(newTrip);
    }

    // Add helpful default checklist items for the selected trip
    List<String> defaultItems = [
      'Passport / National ID',
      'Comfortable walking shoes',
      'Sunscreen & hat',
      'Power bank & charger',
    ];

    for (String title in defaultItems) {
      ChecklistItem item = ChecklistItem(
        uuid.v4(),
        tripId,
        title,
        0,
      );
      await DatabaseService.instance.insertChecklistItem(item);
    }

    trips = await DatabaseService.instance.getAllTrips();
    notifyListeners();
  }

  // Add a custom trip created by the user (Starts as Pending until paid)
  Future<void> addCustomTrip(
      String title,
      String destinationName,
      String startDate,
      String endDate,
      int travelersCount,
      double totalCost,
      String notes,
      ) async {
    String tripId = uuid.v4();
    int syncedFlag = isOnline ? 1 : 0;

    Trip customTrip = Trip(
      tripId,
      title,
      destinationName,
      startDate,
      endDate,
      travelersCount,
      totalCost,
      notes,
      syncedFlag,
      paidAmount: 0.0,
      paymentStatus: 'Pending',
    );

    await DatabaseService.instance.insertTrip(customTrip);

    if (isOnline) {
      await ApiService.instance.syncTripToServer(customTrip);
    }

    trips = await DatabaseService.instance.getAllTrips();
    notifyListeners();
  }

  // Process Full or Half payment to confirm a trip
  Future<void> processTripPayment(
      String tripId,
      double updatedPaidAmount,
      String newStatus,
      ) async {
    await DatabaseService.instance.updateTripPayment(
      tripId,
      updatedPaidAmount,
      newStatus,
    );

    if (isOnline) {
      Trip updatedTrip = trips.firstWhere((t) => t.id == tripId);
      updatedTrip.paidAmount = updatedPaidAmount;
      updatedTrip.paymentStatus = newStatus;
      await ApiService.instance.updateTripOnServer(updatedTrip);
    }

    trips = await DatabaseService.instance.getAllTrips();
    notifyListeners();
  }

  // Delete a trip by ID
  Future<void> deleteTrip(String tripId) async {
    await DatabaseService.instance.deleteTrip(tripId);

    if (isOnline) {
      await ApiService.instance.deleteTripFromServer(tripId);
    }

    trips = await DatabaseService.instance.getAllTrips();
    notifyListeners();
  }

  // Load checklist items for a selected trip
  Future<void> loadChecklist(String tripId) async {
    checklistItems = await DatabaseService.instance.getChecklistForTrip(tripId);
    notifyListeners();
  }

  // Add a new checklist item to a trip
  Future<void> addChecklistItem(String tripId, String title) async {
    ChecklistItem newItem = ChecklistItem(
      uuid.v4(),
      tripId,
      title,
      0,
    );
    await DatabaseService.instance.insertChecklistItem(newItem);
    await loadChecklist(tripId);
  }

  // Toggle completed checkbox (0 <-> 1)
  Future<void> toggleChecklistItem(ChecklistItem item) async {
    int updatedStatus = item.isCompleted == 1 ? 0 : 1;
    ChecklistItem updatedItem = ChecklistItem(
      item.id,
      item.tripId,
      item.title,
      updatedStatus,
    );
    await DatabaseService.instance.updateChecklistItem(updatedItem);
    await loadChecklist(item.tripId);
  }

  // Delete a checklist item
  Future<void> deleteChecklistItem(ChecklistItem item) async {
    await DatabaseService.instance.deleteChecklistItem(item.id);
    await loadChecklist(item.tripId);
  }
}
