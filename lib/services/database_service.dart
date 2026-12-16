import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/destination.dart';
import '../models/tour_package.dart';
import '../models/trip.dart';
import '../models/checklist_item.dart';

// Service class to manage all offline SQLite database operations
class DatabaseService {
  // Single shared instance of DatabaseService
  static DatabaseService instance = DatabaseService();
  static Database? _database;


  Future<Database> getDatabase() async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  // Open lanka_explorer.db on the device
  Future<Database> _initDatabase() async {
    String dbPath = await getDatabasesPath();
    String fullPath = join(dbPath, 'lanka_explorer.db');

    return await openDatabase(
      fullPath,
      version: 2, // Upgraded to version 2 for payment tracking
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  // Upgrade existing database without losing registered users
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE trips ADD COLUMN paidAmount REAL DEFAULT 0.0');
      await db.execute(
          "ALTER TABLE trips ADD COLUMN paymentStatus TEXT DEFAULT 'Pending'");
    }
  }

  // Create tables and insert default sample data
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        email TEXT PRIMARY KEY,
        name TEXT,
        password TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS destinations (
        id TEXT PRIMARY KEY,
        name TEXT,
        district TEXT,
        category TEXT,
        description TEXT,
        bestSeason TEXT,
        imageUrl TEXT,
        rating REAL,
        estimatedCost REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tour_packages (
        id TEXT PRIMARY KEY,
        title TEXT,
        routeSummary TEXT,
        durationDays INTEGER,
        pricePerPerson REAL,
        highlights TEXT,
        imageUrl TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS trips (
        id TEXT PRIMARY KEY,
        title TEXT,
        destinationName TEXT,
        startDate TEXT,
        endDate TEXT,
        travelersCount INTEGER,
        totalCost REAL,
        paidAmount REAL DEFAULT 0.0,
        paymentStatus TEXT DEFAULT 'Pending',
        notes TEXT,
        isSynced INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS checklist_items (
        id TEXT PRIMARY KEY,
        tripId TEXT,
        title TEXT,
        isCompleted INTEGER
      )
    ''');

    await _insertInitialData(db);
  }

  // Register a new user in SQLite
  Future<String?> registerUser(
      String name, String email, String password) async {
    Database db = await getDatabase();
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        email TEXT PRIMARY KEY,
        name TEXT,
        password TEXT
      )
    ''');

    String formattedEmail = email.toLowerCase().trim();

    // Check if user already exists
    List<Map<String, dynamic>> existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [formattedEmail],
    );

    if (existing.isNotEmpty) {
      return 'An account with this email already exists. Please log in.';
    }

    await db.insert(
      'users',
      {
        'email': formattedEmail,
        'name': name.trim(),
        'password': password.trim(),
      },
    );

    return null; // Success (no error message)
  }

  // Validate user login credentials against SQLite
  Future<Map<String, String>?> validateUserLogin(
      String email, String password) async {
    Database db = await getDatabase();
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        email TEXT PRIMARY KEY,
        name TEXT,
        password TEXT
      )
    ''');

    String formattedEmail = email.toLowerCase().trim();

    List<Map<String, dynamic>> userRows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [formattedEmail],
    );

    if (userRows.isEmpty) {
      return {
        'error': 'No account found with this email. Please register first.'
      };
    }

    var user = userRows.first;
    String storedPassword = (user['password'] ?? '').toString();

    if (storedPassword != password.trim()) {
      return {
        'error': 'Incorrect password. Please enter your correct password.'
      };
    }

    return {'success': 'true', 'name': (user['name'] ?? 'Tourist').toString()};
  }

  // Get user profile details for My Profile screen
  Future<Map<String, String>?> getUserProfile(String email) async {
    Database db = await getDatabase();
    List<Map<String, dynamic>> rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
    );
    if (rows.isEmpty) return null;
    return {
      'name': (rows.first['name'] ?? 'Tourist').toString(),
      'email': (rows.first['email'] ?? '').toString(),
    };
  }

  // Update user's display name from My Profile screen
  Future<void> updateUserName(String email, String newName) async {
    Database db = await getDatabase();
    await db.update(
      'users',
      {'name': newName.trim()},
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
    );
  }

  // Get curated seeds for Destinations
  List<Destination> _getSeedDestinations() {
    return [
      Destination(
        'dest_1',
        'Sigiriya Lion Rock',
        'Matale',
        'Heritage',
        'Ancient 5th century rock fortress with world-famous frescoes, mirror wall, and panoramic views of central Sri Lanka.',
        'Jan - Apr',
        'images/Sigiriya.jpeg',
        4.9,
        35.0,
      ),
      Destination(
        'dest_2',
        'Anuradhapura Sacred City & Ruwanwelisaya',
        'Anuradhapura',
        'Heritage',
        'Historic ancient capital featuring the magnificent white Ruwanwelisaya Stupa, Jaya Sri Maha Bodhi, and ancient monastery ruins.',
        'Feb - Sep',
        'images/Anuradhapura.jpeg',
        4.8,
        30.0,
      ),
      Destination(
        'dest_3',
        'Nine Arches Bridge, Ella',
        'Badulla',
        'Hill Country',
        'Famous stone railway viaduct surrounded by lush tea estates, rolling hills, and misty mountain landscapes.',
        'Jan - May',
        'images/Ninearch.jpeg',
        4.8,
        15.0,
      ),
      Destination(
        'dest_4',
        'Galle Dutch Fort',
        'Galle',
        'Beaches',
        'Historic UNESCO coastal fortress featuring 16th century ramparts, lighthouse, ocean views, and charming cobblestone streets.',
        'Dec - Apr',
        'images/Galle.jpeg',
        4.7,
        20.0,
      ),
      Destination(
        'dest_5',
        'Yala National Park Wildlife Safari',
        'Hambantota',
        'Wildlife',
        'Premier wildlife reserve famous for 4x4 jeep safaris, wild elephant herds, leopards, and tropical bird life.',
        'Feb - Jul',
        'images/Yala2.jpeg',
        4.8,
        65.0,
      ),
      Destination(
        'dest_6',
        'Mirissa Beach & Whale Spotting',
        'Matara',
        'Beaches',
        'Tropical palm-fringed golden beach famous for blue whale watching excursions, surfing, and beachside dining.',
        'Nov - Apr',
        'images/Mirissa.jpeg',
        4.9,
        25.0,
      ),
      Destination(
        'dest_7',
        'Temple of the Tooth Relic, Kandy',
        'Kandy',
        'Heritage',
        'Sacred Buddhist temple complex housing the relic of the tooth of the Buddha located in royal palace gardens.',
        'All Year',
        'images/ToothRelic.webp',
        4.8,
        18.0,
      ),
      Destination(
        'dest_8',
        'Nuwara Eliya Tea Gardens',
        'Nuwara Eliya',
        'Hill Country',
        'Scenic high-altitude hill resort known as Little England, featuring tea factories, cool mountain climate, and waterfalls.',
        'Mar - Aug',
        'images/Nuwaraeliya.jpeg',
        4.7,
        22.0,
      ),
      Destination(
        'dest_9',
        'Polonnaruwa Ancient Kingdom',
        'Polonnaruwa',
        'Heritage',
        'Ancient royal city featuring colossal stone Buddha statues at Gal Vihara, royal palace ruins, and ancient stupas.',
        'Feb - Oct',
        'images/Polonnaruw.jpeg',
        4.8,
        25.0,
      ),
      Destination(
        'dest_10',
        'Udawalawe Elephant Sanctuary',
        'Ratnapura',
        'Wildlife',
        'Renowned sanctuary guaranteeing sightings of large herds of wild Asian elephants around the reservoir basin.',
        'All Year',
        'images/Udawalawa.jpeg',
        4.8,
        55.0,
      ),
      Destination(
        'dest_11',
        'Unawatuna Coral Beach',
        'Galle',
        'Beaches',
        'Picturesque banana-shaped bay featuring turquoise waters, coral reef snorkeling, and vibrant beachfront cafes.',
        'Nov - Apr',
        'images/Unawatuna.webp',
        4.7,
        15.0,
      ),
      Destination(
        'dest_12',
        'Horton Plains & World\'s End',
        'Nuwara Eliya',
        'Hill Country',
        'Misty highland plateau nature reserve culminating in a dramatic 880-meter vertical sheer drop precipice.',
        'Jan - Mar',
        'images/Hortonplains.jpg',
        4.9,
        30.0,
      ),
    ];
  }

  // Get curated seeds for Tour Packages
  List<TourPackage> _getSeedPackages() {
    return [
      TourPackage(
        'pkg_1',
        '3-Day Anuradhapura & Sigiriya Heritage Tour',
        'Anuradhapura -> Sigiriya',
        3,
        195.0,
        'Day 1: Ruwanwelisaya Stupa & Anuradhapura Sacred City\nDay 2: Sigiriya Lion Rock Fortress & Frescoes\nDay 3: Dambulla Cave Temple & Return\nIncludes AC vehicle transport, guide, and 2 nights stay.',
        'images/Pkg1.jpeg',
      ),
      TourPackage(
        'pkg_2',
        '4-Day Hill Country, Kandy & Ella Railway Tour',
        'Kandy -> Nuwara Eliya -> Ella',
        4,
        260.0,
        'Day 1: Temple of the Tooth in Kandy & Cultural Dance\nDay 2: Nuwara Eliya Tea Plantation & Gregory Lake\nDay 3: Scenic Mountain Train Ride & Nine Arches Bridge Ella\nDay 4: Little Adam\'s Peak & Return\nIncludes private AC transport, guide, and 3 nights stay.',
        'images/Pkg2.jpeg',
      ),
      TourPackage(
        'pkg_3',
        '3-Day Southern Coast Beach & Yala Safari Tour',
        'Galle -> Mirissa -> Yala',
        3,
        230.0,
        'Day 1: Galle Dutch Fort & Cobblestone Ramparts\nDay 2: Mirissa Beach & Blue Whale Watching Boat Excursion\nDay 3: Yala 4x4 Elephant & Leopard Wildlife Safari\nIncludes private transport, 4x4 safari jeep, and 2 nights stay.',
        'images/Pkg3.jpeg',
      ),
      TourPackage(
        'pkg_4',
        '5-Day Island Highlights Explorer Tour',
        'Colombo -> Kandy -> Ella -> Yala -> Galle',
        5,
        380.0,
        'Day 1: Colombo City Tour & Travel to Kandy\nDay 2: Temple of Tooth & Tea Factory Nuwara Eliya\nDay 3: Nine Arches Bridge & Ella Gap Viewpoint\nDay 4: Yala 4x4 Wildlife Safari Excursion\nDay 5: Galle Fort Sunset Walk & Return\nIncludes private AC van, driver-guide, entry tickets & 4 nights hotel stay.',
        'images/Pkg4.jpeg',
      ),
      TourPackage(
        'pkg_5',
        '2-Day Udawalawe & Yala Wildlife Safari',
        'Udawalawe -> Yala',
        2,
        165.0,
        'Day 1: Udawalawe Elephant Transit Home & Afternoon Safari\nDay 2: Early Morning Yala National Park Leopard Safari & Return\nIncludes 4x4 safari jeeps, park tickets, guide & 1 night lodge stay.',
        'images/Pkg5.jpeg',
      ),
      TourPackage(
        'pkg_6',
        '3-Day Mirissa Whale Spotting & Beach Getaway',
        'Bentota -> Hikkaduwa -> Mirissa',
        3,
        185.0,
        'Day 1: Bentota River Safari & Hikkaduwa Turtle Beach\nDay 2: Early Morning Mirissa Ocean Whale Watching & Surfing\nDay 3: Coconut Tree Hill & Sunset Lounge Beach Walk\nIncludes hotel stay, boat ticket & coastal transport.',
        'images/Pkg6.jpeg',
      ),
    ];
  }

  // Insert sample destinations and pre-made tour packages
  Future<void> _insertInitialData(Database db) async {
    for (Destination d in _getSeedDestinations()) {
      await db.insert(
        'destinations',
        d.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    for (TourPackage p in _getSeedPackages()) {
      await db.insert(
        'tour_packages',
        p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get all destinations from SQLite (syncing seed updates)
  Future<List<Destination>> getAllDestinations() async {
    Database db = await getDatabase();
    for (Destination d in _getSeedDestinations()) {
      await db.insert(
        'destinations',
        d.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    var rows = await db.query('destinations');
    return rows.map((row) => Destination.fromMap(row)).toList();
  }

  // Get all tour packages from SQLite (syncing seed updates)
  Future<List<TourPackage>> getAllTourPackages() async {
    Database db = await getDatabase();
    for (TourPackage p in _getSeedPackages()) {
      await db.insert(
        'tour_packages',
        p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    var rows = await db.query('tour_packages');
    return rows.map((row) => TourPackage.fromMap(row)).toList();
  }

  // Insert or replace a trip in SQLite
  Future<void> insertTrip(Trip trip) async {
    Database db = await getDatabase();
    await db.insert(
      'trips',
      trip.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all trips from SQLite
  Future<List<Trip>> getAllTrips() async {
    Database db = await getDatabase();
    var rows = await db.query('trips');
    return rows.map((row) => Trip.fromMap(row)).toList();
  }

  // Update an existing trip in SQLite
  Future<void> updateTrip(Trip trip) async {
    Database db = await getDatabase();
    await db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  // Update trip payment (Full or Half payment) to confirm the trip
  Future<void> updateTripPayment(
      String tripId, double paidAmount, String paymentStatus) async {
    Database db = await getDatabase();
    await db.update(
      'trips',
      {
        'paidAmount': paidAmount,
        'paymentStatus': paymentStatus,
      },
      where: 'id = ?',
      whereArgs: [tripId],
    );
  }

  // Delete a trip and its checklist items from SQLite
  Future<void> deleteTrip(String id) async {
    Database db = await getDatabase();
    await db.delete('trips', where: 'id = ?', whereArgs: [id]);
    await db.delete('checklist_items', where: 'tripId = ?', whereArgs: [id]);
  }

  // Insert a checklist item into SQLite
  Future<void> insertChecklistItem(ChecklistItem item) async {
    Database db = await getDatabase();
    await db.insert(
      'checklist_items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get checklist items belonging to a specific trip
  Future<List<ChecklistItem>> getChecklistForTrip(String tripId) async {
    Database db = await getDatabase();
    var rows = await db.query(
      'checklist_items',
      where: 'tripId = ?',
      whereArgs: [tripId],
    );
    return rows.map((row) => ChecklistItem.fromMap(row)).toList();
  }

  // Update a checklist item (for example, completed status)
  Future<void> updateChecklistItem(ChecklistItem item) async {
    Database db = await getDatabase();
    await db.update(
      'checklist_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // Delete a checklist item from SQLite
  Future<void> deleteChecklistItem(String id) async {
    Database db = await getDatabase();
    await db.delete('checklist_items', where: 'id = ?', whereArgs: [id]);
  }
}