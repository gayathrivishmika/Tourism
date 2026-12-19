import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/destination.dart';
import '../models/tour_package.dart';
import '../models/trip.dart';
import '../providers/tour_provider.dart';
import 'checklist_screen.dart';
import 'destination_detail_screen.dart';
import 'package:lanka_explorer/screens/package_detail_screen.dart';

Widget buildSafeImage(String path, {BoxFit fit = BoxFit.cover}) {
  if (path.isEmpty) {
    return Container(
      color: Color(0xFF00796B),
      child: Center(
        child: Icon(Icons.landscape, size: 50, color: Colors.white70),
      ),
    );
  }
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      fit: fit,
      errorBuilder: (c, e, s) => Container(
        color: Color(0xFF00796B),
        child: Center(
          child: Icon(Icons.landscape, size: 50, color: Colors.white70),
        ),
      ),
    );
  }
  return Image.asset(
    path,
    fit: fit,
    errorBuilder: (c, e, s) => Container(
      color: Color(0xFF00796B),
      child: Center(
        child: Icon(Icons.landscape, size: 50, color: Colors.white70),
      ),
    ),
  );
}

// Main screen after login/register with Explore, Tour Packages, My Trips, and My Profile tabs
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentTabIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load initial destinations, tour packages, and trips from SQLite
    Future.microtask(() {
      if (!mounted) return;
      Provider.of<TourProvider>(context, listen: false).loadInitialData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Open a dialog to select dates and travelers count for a TourPackage
  void showSelectPackageDialog(TourPackage pkg) {
    TextEditingController startDateController =
    TextEditingController(text: '2026-12-20');
    TextEditingController endDateController =
    TextEditingController(text: '2026-12-23');
    TextEditingController travelersController =
    TextEditingController(text: '1');
    TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.card_travel, color: Color(0xFF00796B)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Book Package',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pkg.title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                SizedBox(height: 4),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFFE0F2F1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '\$${pkg.pricePerPerson.toStringAsFixed(0)} per person (${pkg.durationDays} Days)',
                    style: TextStyle(
                      color: Color(0xFF00796B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                SizedBox(height: 14),
                TextField(
                  controller: startDateController,
                  decoration: InputDecoration(
                    labelText: 'Start Date (YYYY-MM-DD)',
                    prefixIcon: Icon(Icons.calendar_today, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: endDateController,
                  decoration: InputDecoration(
                    labelText: 'End Date (YYYY-MM-DD)',
                    prefixIcon: Icon(Icons.event, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: travelersController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Number of Persons',
                    prefixIcon: Icon(Icons.people, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: notesController,
                  decoration: InputDecoration(
                    labelText: 'Notes (optional)',
                    prefixIcon: Icon(Icons.note, size: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00796B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                int count = int.tryParse(travelersController.text.trim()) ?? 1;
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);

                await Provider.of<TourProvider>(context, listen: false)
                    .selectTourPackage(
                  pkg,
                  startDateController.text.trim(),
                  endDateController.text.trim(),
                  count,
                  notesController.text.trim(),
                );

                if (!mounted) return;
                navigator.pop();
                setState(() {
                  currentTabIndex = 2; // Switch to My Trips tab
                });

                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF00796B),
                    content: Text(
                        'Trip added as Pending! Complete checkout to confirm.'),
                  ),
                );
              },
              child: Text('Add to My Trips'),
            ),
          ],
        );
      },
    );
  }

  // Open Bank Card Checkout Sheet with strict validation and transaction processing
  void _showCheckoutSheet(Trip trip) {
    bool isFullPayment = true;
    String selectedBank = 'Commercial Bank';
    final List<String> banks = [
      'Commercial Bank',
      'Sampath Bank',
      'Hatton National Bank (HNB)',
      'Bank of Ceylon (BOC)',
      'Nations Trust Bank (NTB)',
      'People\'s Bank',
      'Seylan Bank',
      'HSBC Sri Lanka',
    ];

    final TextEditingController nameController = TextEditingController();
    final TextEditingController cardController = TextEditingController();
    final TextEditingController expiryController = TextEditingController();
    final TextEditingController cvvController = TextEditingController();

    String checkoutError = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final double payableTotal =
                trip.remainingBalance > 0 ? trip.remainingBalance : trip.totalCost;
            final double halfAmount = payableTotal / 2;
            final double amountToPay = isFullPayment ? payableTotal : halfAmount;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.payment, color: Color(0xFF00796B)),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Bank Payment Checkout',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${trip.title} • ${trip.travelersCount} Traveler(s)',
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                    Divider(height: 20),

                    // Payment Amount Option Selection
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => isFullPayment = true),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isFullPayment ? Color(0xFFE0F2F1) : Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isFullPayment ? Color(0xFF00796B) : Colors.grey[300]!,
                                  width: isFullPayment ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Full Payment',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: isFullPayment ? Color(0xFF00796B) : Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '\$${payableTotal.toStringAsFixed(0)} (100%)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF00796B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => isFullPayment = false),
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: !isFullPayment ? Color(0xFFE0F2F1) : Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: !isFullPayment ? Color(0xFF00796B) : Colors.grey[300]!,
                                  width: !isFullPayment ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '50% Advance',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: !isFullPayment ? Color(0xFF00796B) : Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    '\$${halfAmount.toStringAsFixed(0)} (Deposit)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF00796B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16),

                    // Bank Selection Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedBank,
                      decoration: InputDecoration(
                        labelText: 'Select Bank',
                        prefixIcon: Icon(Icons.account_balance, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      items: banks
                          .map((b) => DropdownMenuItem(value: b, child: Text(b, style: TextStyle(fontSize: 14))))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => selectedBank = val);
                      },
                    ),

                    SizedBox(height: 12),

                    // Cardholder Name
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Cardholder Name',
                        hintText: 'e.g. S. T. Rashmika',
                        prefixIcon: Icon(Icons.person, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),

                    SizedBox(height: 12),

                    // Card Number
                    TextField(
                      controller: cardController,
                      keyboardType: TextInputType.number,
                      maxLength: 19,
                      decoration: InputDecoration(
                        labelText: 'Card Number (16 Digits)',
                        hintText: '4532 1234 5678 9012',
                        counterText: '',
                        prefixIcon: Icon(Icons.credit_card, color: Color(0xFF00796B)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),

                    SizedBox(height: 12),

                    // Expiry Date & CVV Row
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: expiryController,
                            keyboardType: TextInputType.datetime,
                            maxLength: 5,
                            decoration: InputDecoration(
                              labelText: 'Expiry (MM/YY)',
                              hintText: '11/28',
                              counterText: '',
                              prefixIcon: Icon(Icons.calendar_month, color: Color(0xFF00796B)),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 4,
                            decoration: InputDecoration(
                              labelText: 'CVV',
                              hintText: '123',
                              counterText: '',
                              prefixIcon: Icon(Icons.lock, color: Color(0xFF00796B)),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (checkoutError.isNotEmpty) ...[
                      SizedBox(height: 12),
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red[200]!),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.error_outline, color: Colors.red, size: 18),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                checkoutError,
                                style: TextStyle(color: Colors.red[800], fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    SizedBox(height: 18),

                    // Submit Payment Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF00796B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          String name = nameController.text.trim();
                          String rawCard = cardController.text.replaceAll(' ', '').trim();
                          String expiry = expiryController.text.trim();
                          String cvv = cvvController.text.trim();

                          // Strict Form Validation
                          if (name.length < 3) {
                            setModalState(() => checkoutError = 'Please enter full Cardholder Name.');
                            return;
                          }
                          if (rawCard.length < 16 || !RegExp(r'^[0-9]+$').hasMatch(rawCard)) {
                            setModalState(() => checkoutError = 'Please enter valid 16-digit Card Number.');
                            return;
                          }
                          if (!RegExp(r'^(0[1-9]|1[0-2])/[0-9]{2}$').hasMatch(expiry)) {
                            setModalState(() => checkoutError = 'Please enter Expiry Date in MM/YY format (e.g. 11/28).');
                            return;
                          }
                          if (cvv.length < 3 || !RegExp(r'^[0-9]+$').hasMatch(cvv)) {
                            setModalState(() => checkoutError = 'Please enter valid 3-digit CVV security code.');
                            return;
                          }

                          setModalState(() => checkoutError = '');
                          Navigator.pop(sheetContext);

                          // Process Payment via Bank Dialog
                          _processBankPaymentSimulation(
                            trip: trip,
                            bankName: selectedBank,
                            cardLastFour: rawCard.substring(rawCard.length - 4),
                            amountToPay: amountToPay,
                          );
                        },
                        child: Text(
                          'Pay \$${amountToPay.toStringAsFixed(0)} & Confirm Trip',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Simulate Bank Gateway Payment & deduction
  void _processBankPaymentSimulation({
    required Trip trip,
    required String bankName,
    required String cardLastFour,
    required double amountToPay,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF00796B)),
                SizedBox(height: 20),
                Text(
                  'Connecting to $bankName...',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  'Deducting \$${amountToPay.toStringAsFixed(0)} from card ending in •••• $cardLastFour',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Simulate 2 seconds bank processing delay
    Future.delayed(Duration(seconds: 2), () async {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      final double updatedPaid = trip.paidAmount + amountToPay;
      final String newStatus =
          (updatedPaid >= trip.totalCost - 0.01) ? 'Fully Paid' : 'Half Paid';

      await Provider.of<TourProvider>(context, listen: false).processTripPayment(
        trip.id,
        updatedPaid,
        newStatus,
      );

      // Show Payment Success Receipt Dialog
      if (!mounted) return;
      _showPaymentReceiptDialog(
        bankName: bankName,
        cardLastFour: cardLastFour,
        paidAmount: amountToPay,
        totalCost: trip.totalCost,
        updatedPaid: updatedPaid,
        status: newStatus,
        tripTitle: trip.title,
      );
    });
  }

  // Show Payment Success Receipt Modal
  void _showPaymentReceiptDialog({
    required String bankName,
    required String cardLastFour,
    required double paidAmount,
    required double totalCost,
    required double updatedPaid,
    required String status,
    required String tripTitle,
  }) {
    double remaining = totalCost - updatedPaid;
    if (remaining < 0) remaining = 0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Column(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF00796B), size: 55),
              SizedBox(height: 10),
              Text(
                'Payment Successful!',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
              ),
              SizedBox(height: 4),
              Text(
                'Trip Status: $status (Confirmed)',
                style: TextStyle(fontSize: 13, color: Color(0xFF00796B), fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildReceiptRow('Bank', bankName),
                    _buildReceiptRow('Card Used', '•••• $cardLastFour'),
                    _buildReceiptRow('Paid Now', '\$${paidAmount.toStringAsFixed(0)}'),
                    _buildReceiptRow('Total Price', '\$${totalCost.toStringAsFixed(0)}'),
                    _buildReceiptRow('Remaining', '\$${remaining.toStringAsFixed(0)}'),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00796B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text('View Confirmed Trip'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }

  // Navigate to Destination Details Screen
  void _openDestinationDetail(Destination d) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DestinationDetailScreen(destination: d),
      ),
    );
  }

  // Navigate to Package Details Screen
  void _openPackageDetail(TourPackage pkg) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PackageDetailScreen(
          package: pkg,
          onSelectPackage: (selectedPkg) => showSelectPackageDialog(selectedPkg),
        ),
      ),
    );
  }

  // Helper method to get category icon
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Heritage':
        return Icons.account_balance;
      case 'Hill Country':
        return Icons.landscape;
      case 'Beaches':
        return Icons.beach_access;
      case 'Wildlife':
        return Icons.pets;
      default:
        return Icons.explore;
    }
  }

  // Tab 1: Sri Lanka Destinations Tour Guide (Trip.com Modern Style)
  Widget buildExploreTab(TourProvider provider) {
    List<Map<String, dynamic>> categories = [
      {'name': 'All', 'icon': Icons.grid_view},
      {'name': 'Heritage', 'icon': Icons.account_balance},
      {'name': 'Hill Country', 'icon': Icons.landscape},
      {'name': 'Beaches', 'icon': Icons.beach_access},
      {'name': 'Wildlife', 'icon': Icons.pets},
    ];

    List<Destination> baseList = provider.getFilteredDestinations();

    // Filter by search query if any
    List<Destination> list = baseList.where((d) {
      if (_searchQuery.isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      return d.name.toLowerCase().contains(query) ||
          d.district.toLowerCase().contains(query) ||
          d.category.toLowerCase().contains(query) ||
          d.description.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        // Top Trip.com Style Search Header Card
        Container(
          color: Color(0xFF00796B),
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Where to next in Sri Lanka?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search destinations, towns, heritage sites...',
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: Color(0xFF00796B)),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding:
                    EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Category Filter Horizontal Pills
        Container(
          height: 56,
          color: Colors.white,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              String cat = categories[index]['name'];
              IconData icon = categories[index]['icon'];
              bool isSelected = provider.selectedCategory == cat;

              return Padding(
                padding: EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => provider.setCategory(cat),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? Color(0xFF00796B) : Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Color(0xFF00796B)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          size: 16,
                          color: isSelected ? Colors.white : Color(0xFF475569),
                        ),
                        SizedBox(width: 6),
                        Text(
                          cat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Color(0xFF334155),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        Divider(height: 1, thickness: 1, color: Colors.grey[200]),

        // Destination cards list (Trip.com Style)
        Expanded(
          child: list.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 50, color: Colors.grey[400]),
                SizedBox(height: 8),
                Text(
                  'No destinations found.',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: EdgeInsets.fromLTRB(14, 14, 14, 20),
            itemCount: list.length,
            itemBuilder: (context, index) {
              Destination d = list[index];
              String imageUrl =
              d.imageUrl.isNotEmpty ? d.imageUrl : 'images/Unawatuna.webp';

              return GestureDetector(
                onTap: () => _openDestinationDetail(d),
                child: Container(
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card Hero Image with Badge Overlays
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Hero(
                              tag: 'dest_img_${d.id}',
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: buildSafeImage(imageUrl, fit: BoxFit.cover),
                              ),
                            ),
                          ),

                          // Gradient Overlay for image readability
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withOpacity(0.3),
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.6),
                                  ],
                                  stops: [0.0, 0.4, 1.0],
                                ),
                              ),
                            ),
                          ),

                          // Top Left: Category Tag
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _getCategoryIcon(d.category),
                                    color: Colors.white,
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    d.category,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Top Right: Rating Badge Pill
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Color(0xFF00796B),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.star,
                                      color: Colors.amber, size: 14),
                                  SizedBox(width: 3),
                                  Text(
                                    '${d.rating}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Bottom Image Overlay: Title & District
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        d.name,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          shadows: [
                                            Shadow(
                                              blurRadius: 4,
                                              color: Colors.black54,
                                            ),
                                          ],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: Colors.white70,
                                            size: 13,
                                          ),
                                          SizedBox(width: 2),
                                          Text(
                                            '${d.district} District • Best: ${d.bestSeason}',
                                            style: TextStyle(
                                              color: Colors.white70,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Card Bottom Details & Action Row
                      Padding(
                        padding: EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF475569),
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'From ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      '\$${d.estimatedCost.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00796B),
                                      ),
                                    ),
                                    Text(
                                      ' / person',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),

                                // Tap for details chip
                                Row(
                                  children: [
                                    Text(
                                      'View Details',
                                      style: TextStyle(
                                        color: Color(0xFF00796B),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(
                                      Icons.arrow_forward_ios,
                                      color: Color(0xFF00796B),
                                      size: 12,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // Tab 2: Pre-made Tour Packages (Trip.com Modern Style)
  Widget buildPackagesTab(TourProvider provider) {
    if (provider.packages.isEmpty) {
      return Center(
        child: Text(
          'No tour packages available.',
          style: TextStyle(fontSize: 16, color: Colors.grey[600]),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(14, 14, 14, 20),
      itemCount: provider.packages.length,
      itemBuilder: (context, index) {
        TourPackage pkg = provider.packages[index];
        String pkgUrl =
        pkg.imageUrl.isNotEmpty ? pkg.imageUrl : 'images/Pkg1.jpeg';

        return GestureDetector(
          onTap: () => _openPackageDetail(pkg),
          child: Container(
            margin: EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Package Banner Image
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                      child: AspectRatio(
                        aspectRatio: 16 / 8,
                        child: buildSafeImage(pkgUrl, fit: BoxFit.cover),
                      ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Duration Pill
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding:
                        EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(0xFF00796B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${pkg.durationDays} Days / ${pkg.durationDays - 1} Nights',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    // Title & Route Overlay
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pkg.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.route, color: Colors.amber, size: 14),
                              SizedBox(width: 4),
                              Text(
                                pkg.routeSummary,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Content & Buttons
                Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pkg.highlights,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Color(0xFF475569),
                        ),
                      ),
                      SizedBox(height: 14),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Price per person',
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey[600]),
                              ),
                              Text(
                                '\$${pkg.pricePerPerson.toStringAsFixed(0)}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF00796B),
                                ),
                              ),
                            ],
                          ),
                          Spacer(),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Color(0xFF00796B),
                              side: BorderSide(color: Color(0xFF00796B)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => _openPackageDetail(pkg),
                            child: Text('Details'),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF00796B),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => showSelectPackageDialog(pkg),
                            child: Text('Select'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Tab 3: Selected Packages / Planned Trips with Payment Confirmation
  Widget buildTripsTab(TourProvider provider) {
    if (provider.trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.luggage_outlined, size: 60, color: Colors.grey[400]),
            SizedBox(height: 12),
            Text(
              'No trips planned yet.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF334155),
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Explore destinations or select a tour package to start!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF00796B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(Icons.explore),
              label: Text('Explore Destinations'),
              onPressed: () {
                setState(() {
                  currentTabIndex = 0;
                });
              },
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(14, 14, 14, 20),
      itemCount: provider.trips.length,
      itemBuilder: (context, index) {
        Trip trip = provider.trips[index];
        final bool confirmed = trip.isConfirmed;

        return Container(
          margin: EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        trip.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                      icon: Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => provider.deleteTrip(trip.id),
                    ),
                  ],
                ),
                SizedBox(height: 8),

                // Confirmation & Payment Status Badge
                Row(
                  children: [
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: confirmed
                            ? Color(0xFFE0F2F1)
                            : Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: confirmed
                              ? Color(0xFF00796B)
                              : Colors.orange,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            confirmed
                                ? Icons.verified
                                : Icons.pending_actions,
                            size: 14,
                            color: confirmed
                                ? Color(0xFF00796B)
                                : Colors.orange[800],
                          ),
                          SizedBox(width: 4),
                          Text(
                            confirmed
                                ? 'Confirmed • ${trip.paymentStatus}'
                                : 'Pending Payment',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: confirmed
                                  ? Color(0xFF00796B)
                                  : Colors.orange[900],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Color(0xFF00796B), size: 16),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        trip.destinationName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${trip.travelersCount} Traveler(s)',
                        style: TextStyle(
                          color: Color(0xFF334155),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        color: Colors.grey[600], size: 14),
                    SizedBox(width: 4),
                    Text(
                      '${trip.startDate} to ${trip.endDate}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    ),
                  ],
                ),

                if (trip.paidAmount > 0) ...[
                  SizedBox(height: 6),
                  Text(
                    'Paid: \$${trip.paidAmount.toStringAsFixed(0)}  •  Remaining: \$${trip.remainingBalance.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00796B),
                    ),
                  ),
                ],

                Divider(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Cost',
                          style:
                          TextStyle(fontSize: 11, color: Colors.grey[600]),
                        ),
                        Text(
                          '\$${trip.totalCost.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00796B),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        if (!confirmed) ...[
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: Icon(Icons.shopping_cart_checkout, size: 18),
                            label: Text('Checkout'),
                            onPressed: () => _showCheckoutSheet(trip),
                          ),
                          SizedBox(width: 8),
                        ],
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Color(0xFF00796B),
                            side: BorderSide(color: Color(0xFF00796B)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: Icon(Icons.checklist, size: 18),
                          label: Text('Checklist'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChecklistScreen(trip: trip),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Tab 4: My Profile Screen
  Widget buildProfileTab(TourProvider provider) {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        // Profile Header Card
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFFE0F2F1),
                child: Icon(Icons.person, size: 36, color: Color(0xFF00796B)),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.currentUserName,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      provider.currentUserEmail.isNotEmpty
                          ? provider.currentUserEmail
                          : 'Offline Explorer Account',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.edit, color: Color(0xFF00796B)),
                onPressed: () => _showEditNameDialog(provider),
              ),
            ],
          ),
        ),

        SizedBox(height: 16),

        // Trip Stats Row
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Trips',
                '${provider.trips.length}',
                Icons.luggage,
                Color(0xFF00796B),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                'Confirmed',
                '${provider.confirmedTripsCount}',
                Icons.verified,
                Colors.green[700]!,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                'Pending',
                '${provider.pendingTripsCount}',
                Icons.pending_actions,
                Colors.orange[800]!,
              ),
            ),
          ],
        ),

        SizedBox(height: 18),

        // Account & App Info Card
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.luggage, color: Color(0xFF00796B)),
                title: Text('Manage My Trips & Payments'),
                trailing: Icon(Icons.arrow_forward_ios, size: 15),
                onTap: () => setState(() => currentTabIndex = 2),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(
                  provider.isOnline ? Icons.wifi : Icons.wifi_off,
                  color: Color(0xFF00796B),
                ),
                title: Text('Storage Mode'),
                subtitle: Text(
                  provider.isOnline
                      ? 'Online • SQLite Local Cache Active'
                      : 'Offline Mode • Local SQLite Database',
                ),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.logout, color: Colors.redAccent),
                title: Text(
                  'Log Out',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  provider.setCurrentUser('Tourist', '');
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(TourProvider provider) {
    final TextEditingController nameController =
    TextEditingController(text: provider.currentUserName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Profile Name'),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: 'Full Name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF00796B),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final nav = Navigator.of(context);
              await provider.updateProfileName(nameController.text);
              if (mounted) nav.pop();
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    TourProvider provider = Provider.of<TourProvider>(context);

    List<Widget> tabs = [
      buildExploreTab(provider),
      buildPackagesTab(provider),
      buildTripsTab(provider),
      buildProfileTab(provider),
    ];

    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Color(0xFF00796B),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.explore, size: 20, color: Colors.white),
            ),
            SizedBox(width: 10),
            Text(
              'Lanka Explorer',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(provider.isOnline ? Icons.wifi : Icons.wifi_off),
            tooltip: provider.isOnline ? 'Online' : 'Offline Mode',
            onPressed: () {
              provider.checkConnection();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  duration: Duration(seconds: 1),
                  content: Text(
                    provider.isOnline
                        ? 'App is Online'
                        : 'Offline Mode: Data saved locally in SQLite',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: provider.isLoading
          ? Center(
        child: CircularProgressIndicator(color: Color(0xFF00796B)),
      )
          : tabs[currentTabIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: currentTabIndex,
          selectedItemColor: Color(0xFF00796B),
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle:
          TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          onTap: (index) {
            setState(() {
              currentTabIndex = index;
            });
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore),
              activeIcon: Icon(Icons.explore_outlined),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.card_travel),
              activeIcon: Icon(Icons.card_travel_outlined),
              label: 'Packages',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.luggage),
              activeIcon: Icon(Icons.luggage_outlined),
              label: 'My Trips',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              activeIcon: Icon(Icons.person_outline),
              label: 'My Profile',
            ),
          ],
        ),
      ),
    );
  }
}