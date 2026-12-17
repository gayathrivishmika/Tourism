import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/destination.dart';
import '../models/tour_package.dart';
import '../models/trip.dart';

// Custom Exception for Network & Connectivity Failures
class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'No internet connection or network timeout.']);
  @override
  String toString() => 'NetworkException: $message';
}

// Custom Exception for Backend API HTTP Errors (4xx, 5xx)
class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, [this.message = 'Backend API returned an error response.']);
  @override
  String toString() => 'ApiException [$statusCode]: $message';
}

// Service layer handling HTTP API endpoints (GET, POST, PUT, DELETE) and server sync
class ApiService {
  static final ApiService instance = ApiService();

  // Simulated REST API endpoint URL
  final String baseUrl = 'https://api.lankaexplorer.lk/v1';
  final Duration timeoutDuration = const Duration(seconds: 3);

  // Helper method to validate HTTP responses and handle invalid status codes
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return true;
      return jsonDecode(response.body);
    } else if (response.statusCode >= 400 && response.statusCode < 500) {
      throw ApiException(response.statusCode, 'Client Error: Invalid Request or Bad Endpoint.');
    } else if (response.statusCode >= 500) {
      throw ApiException(response.statusCode, 'Server Error: Internal Backend Server Failure.');
    } else {
      throw ApiException(response.statusCode, 'Unexpected response status: ${response.statusCode}');
    }
  }

  // Fetch destinations from remote backend server
  Future<List<Destination>?> fetchRemoteDestinations() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/destinations'))
          .timeout(timeoutDuration);

      final data = _handleResponse(response);
      if (data is List) {
        return data.map((json) => Destination.fromMap(json)).toList();
      }
    } on SocketException {
      // Handles no network/offline socket failure
    } on TimeoutException {
      // Handles backend server timeout
    } on ApiException catch (_) {
      // Handles 4xx/5xx API status errors
    } catch (_) {
      // Handles unexpected parsing errors
    }
    return null; // Graceful fallback to local SQLite database
  }

  // Fetch tour packages from remote backend server
  Future<List<TourPackage>?> fetchRemotePackages() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/packages'))
          .timeout(timeoutDuration);

      final data = _handleResponse(response);
      if (data is List) {
        return data.map((json) => TourPackage.fromMap(json)).toList();
      }
    } on SocketException {
      // Network offline
    } on TimeoutException {
      // Server timeout
    } on ApiException catch (_) {
      // API error code
    } catch (_) {
      // General error
    }
    return null; // Graceful fallback to local SQLite
  }

  // Sync newly created trip to backend server
  Future<bool> syncTripToServer(Trip trip) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/trips'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(trip.toMap()),
          )
          .timeout(timeoutDuration);

      _handleResponse(response);
      return true;
    } on SocketException {
      return false; // Connection failed -> keep saved offline in SQLite (isSynced = 0)
    } on TimeoutException {
      return false;
    } on ApiException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  //  Update trip payment status on backend server
  Future<bool> updateTripOnServer(Trip trip) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/trips/${trip.id}'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'paidAmount': trip.paidAmount,
              'paymentStatus': trip.paymentStatus,
              'isSynced': 1,
            }),
          )
          .timeout(timeoutDuration);

      _handleResponse(response);
      return true;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } on ApiException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  // Delete trip from backend server
  Future<bool> deleteTripFromServer(String tripId) async {
    try {
      final response = await http
          .delete(
            Uri.parse('$baseUrl/trips/$tripId'),
          )
          .timeout(timeoutDuration);

      _handleResponse(response);
      return true;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } on ApiException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }
}
