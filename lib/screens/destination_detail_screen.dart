import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/destination.dart';
import '../providers/tour_provider.dart';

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

class DestinationDetailScreen extends StatefulWidget {
  final Destination destination;

  const DestinationDetailScreen({super.key, required this.destination});

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  int _currentImageIndex = 0;
  bool _isFavorite = false;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Get photo list for destination, falling back gracefully to category photos
  List<String> _getPhotos() {
    String mainUrl = widget.destination.imageUrl;
    if (mainUrl.isEmpty) {
      mainUrl =
          'https://images.unsplash.com/photo-1586613835341-78c143aef52c?auto=format&fit=crop&w=1000&q=80';
    }

    // Curate secondary gallery photos based on category/name
    List<String> extraPhotos = [];
    if (widget.destination.name.contains('Sigiriya')) {
      extraPhotos = [
        'images/S2.jpeg',
        'images/S3.jpeg',
      ];
    } else if (widget.destination.name.contains('Anuradhapura')) {
      extraPhotos = [
        'images/A2.jpeg',
        'images/A3.jpeg',
      ];
    } else if (widget.destination.name.contains('Ella')) {
      extraPhotos = [
        'images/E1.jpeg',
        'images/E2.jpeg',
      ];
    } else if (widget.destination.name.contains('Galle')) {
      extraPhotos = [
        'images/G1.jpeg',
        'images/G2.jpeg',
      ];
    } else if (widget.destination.name.contains('Mirissa')) {
      extraPhotos = [
        'images/M1.jpeg',
        'images/M2.jpeg',
      ];

    } else if (widget.destination.name.contains('Kandy')) {
      extraPhotos = [
        'images/K1.jpeg',
        'images/K2.jpeg',
      ];

    } else if (widget.destination.name.contains('Nuwara Eliya')) {
      extraPhotos = [
        'images/N1.jpeg',
        'images/N2.jpeg',
      ];

    } else if (widget.destination.name.contains('Polonnaruwa')) {
      extraPhotos = [
        'images/P1.jpeg',
        'images/P2.jpeg',
      ];

    } else if (widget.destination.name.contains('Udawalawe')) {
      extraPhotos = [
        'images/U1.jpeg',
        'images/U2.jpeg',
      ];

    } else if (widget.destination.name.contains('Unawatuna')) {
      extraPhotos = [
        'images/Unawatun2.jpeg',
        'images/Unawatun3.jpeg',
      ];

    } else if (widget.destination.name.contains('Yala')) {
      extraPhotos = [
        'images/Y1.jpeg',
        'images/Y2.jpeg',

      ];
    } else if (widget.destination.name.contains('Horton Plains')) {
      extraPhotos = [
        'images/H1.jpeg',
        'images/H2.jpeg',
        'images/H3.jpeg',
      ];
    } else {
      extraPhotos = [
        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1000&q=80',
        'https://images.unsplash.com/photo-1566296314736-6eaac1ca0cb9?auto=format&fit=crop&w=1000&q=80',
      ];
    }

    return [mainUrl, ...extraPhotos];
  }

  // Get curated highlights based on destination
  List<Map<String, dynamic>> _getHighlights() {
    String name = widget.destination.name;
    if (name.contains('Sigiriya')) {
      return [
        {'icon': Icons.castle, 'title': 'Ancient Fortress', 'subtitle': '5th century AD palace'},
        {'icon': Icons.palette, 'title': 'Frescoes Wall', 'subtitle': 'World famous cave paintings'},
        {'icon': Icons.landscape, 'title': '360° Summit View', 'subtitle': 'Panoramic views of forest'},
        {'icon': Icons.park, 'title': 'Royal Gardens', 'subtitle': 'Water, boulder & terraced gardens'},
      ];
    } else if (name.contains('Anuradhapura')) {
      return [
        {'icon': Icons.account_balance, 'title': 'Ruwanwelisaya Stupa', 'subtitle': 'Iconic white Buddhist stupa'},
        {'icon': Icons.park, 'title': 'Jaya Sri Maha Bodhi', 'subtitle': 'Oldest historically documented tree'},
        {'icon': Icons.museum, 'title': 'Ancient Monasteries', 'subtitle': 'Rich archaeological sites'},
        {'icon': Icons.history_edu, 'title': 'Kuttam Pokuna', 'subtitle': 'Ancient twin bathing ponds'},
      ];
    } else if (name.contains('Ella')) {
      return [
        {'icon': Icons.train, 'title': 'Scenic Train Route', 'subtitle': 'World-class mountain railway'},
        {'icon': Icons.architecture, 'title': '9 Arch Viaduct', 'subtitle': 'Colonial era stone bridge'},
        {'icon': Icons.hiking, 'title': 'Little Adam\'s Peak', 'subtitle': 'Easy hiking trail with views'},
        {'icon': Icons.waterfall_chart, 'title': 'Ravana Falls', 'subtitle': 'Breathtaking waterfall spot'},
      ];
    } else if (name.contains('Galle')) {
      return [
        {'icon': Icons.fort, 'title': 'UNESCO World Heritage', 'subtitle': '16th century Dutch Fort'},
        {'icon': Icons.light_mode, 'title': 'Galle Lighthouse', 'subtitle': 'Iconic oceanfront landmark'},
        {'icon': Icons.shopping_bag, 'title': 'Cobblestone Streets', 'subtitle': 'Boutiques, cafes & galleries'},
        {'icon': Icons.beach_access, 'title': 'Rampart Ocean Walk', 'subtitle': 'Sunset spot over Indian Ocean'},
      ];
    } else if (name.contains('Yala')) {
      return [
        {'icon': Icons.pets, 'title': 'Leopard Safari', 'subtitle': 'Highest density of leopards'},
        {'icon': Icons.nature, 'title': 'Elephant Herds', 'subtitle': 'Wild elephants in habitat'},
        {'icon': Icons.camera_alt, 'title': 'Wildlife Photography', 'subtitle': 'Over 215 bird species'},
        {'icon': Icons.directions_car, 'title': '4x4 Jeep Safari', 'subtitle': 'Thrilling wilderness tours'},
      ];
    }
    return [
      {'icon': Icons.star, 'title': 'Must Visit Place', 'subtitle': 'Top-rated Sri Lankan destination'},
      {'icon': Icons.photo_camera, 'title': 'Scenic Spot', 'subtitle': 'Great for photography'},
      {'icon': Icons.explore, 'title': 'Guided Tours', 'subtitle': 'Local guides available'},
      {'icon': Icons.wb_sunny, 'title': 'Best Climate', 'subtitle': 'Optimal travel experience'},
    ];
  }

  void _showPlanTripDialog(BuildContext context) {
    TextEditingController startDateController =
        TextEditingController(text: '2026-12-20');
    TextEditingController endDateController =
        TextEditingController(text: '2026-12-22');
    TextEditingController travelersController =
        TextEditingController(text: '2');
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
              Icon(Icons.flight_takeoff, color: Color(0xFF00796B)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Plan Trip to ${widget.destination.name}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Color(0xFF00796B), size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Estimated cost: \$${widget.destination.estimatedCost.toStringAsFixed(0)} / person',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF004D40),
                          ),
                        ),
                      ),
                    ],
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
                    labelText: 'Number of Travelers',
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
                    labelText: 'Trip Notes (optional)',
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
                if (count < 1) count = 1;
                double total = widget.destination.estimatedCost * count;

                final navigator = Navigator.of(context);
                final scaffoldMessenger = ScaffoldMessenger.of(context);

                await Provider.of<TourProvider>(context, listen: false)
                    .addCustomTrip(
                  'Trip to ${widget.destination.name}',
                  widget.destination.name,
                  startDateController.text.trim(),
                  endDateController.text.trim(),
                  count,
                  total,
                  notesController.text.trim(),
                );

                if (!mounted) return;
                navigator.pop();

                scaffoldMessenger.showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF00796B),
                    content: Text('Trip to ${widget.destination.name} added to My Trips!'),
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

  void _showImageFullscreen(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: buildSafeImage(imageUrl, fit: BoxFit.contain),
              ),
            ),
            IconButton(
              icon: CircleAvatar(
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Destination d = widget.destination;
    List<String> photos = _getPhotos();
    List<Map<String, dynamic>> highlights = _getHighlights();

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: Stack(
        children: [
          // Scrollable detail content
          CustomScrollView(
            slivers: [
              // Top Sliver App Bar with Image Carousel
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: Color(0xFF00796B),
                leading: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: Colors.black38,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.black38,
                      child: IconButton(
                        icon: Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.redAccent : Colors.white,
                          size: 20,
                        ),
                        onPressed: () {
                          setState(() {
                            _isFavorite = !_isFavorite;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              duration: Duration(seconds: 1),
                              content: Text(
                                _isFavorite
                                    ? 'Saved to Saved Places'
                                    : 'Removed from Saved Places',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Photo PageView Carousel
                      PageView.builder(
                        controller: _pageController,
                        itemCount: photos.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () => _showImageFullscreen(context, photos[index]),
                            child: Hero(
                              tag: index == 0 ? 'dest_img_${d.id}' : 'dest_img_${d.id}_$index',
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  buildSafeImage(photos[index], fit: BoxFit.cover),
                                  // Gradient Overlay
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Colors.black.withOpacity(0.4),
                                          Colors.transparent,
                                          Colors.black.withOpacity(0.7),
                                        ],
                                        stops: [0.0, 0.4, 1.0],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Carousel Page Indicators & Photo Counter
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Dots
                            Row(
                              children: List.generate(
                                photos.length,
                                (idx) => AnimatedContainer(
                                  duration: Duration(milliseconds: 300),
                                  margin: EdgeInsets.symmetric(horizontal: 3),
                                  width: _currentImageIndex == idx ? 18 : 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _currentImageIndex == idx
                                        ? Colors.white
                                        : Colors.white54,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                            // Photo counter badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.photo_library,
                                      color: Colors.white, size: 13),
                                  SizedBox(width: 4),
                                  Text(
                                    '${_currentImageIndex + 1}/${photos.length}',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Destination Body Info
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 90),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Title & Rating Badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              d.name,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                                height: 1.2,
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFF00796B),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.star, color: Colors.amber, size: 16),
                                SizedBox(width: 4),
                                Text(
                                  '${d.rating}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),

                      // Location & Category Badges
                      Row(
                        children: [
                          Icon(Icons.location_on,
                              color: Color(0xFF00796B), size: 18),
                          SizedBox(width: 4),
                          Text(
                            '${d.district} District, Sri Lanka',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Spacer(),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Color(0xFFE0F2F1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              d.category,
                              style: TextStyle(
                                color: Color(0xFF00796B),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),

                      // Key Quick Specs Card Grid (Trip.com style)
                      Container(
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            _buildInfoStat(
                              Icons.calendar_month,
                              'Best Season',
                              d.bestSeason,
                            ),
                            _buildVerticalDivider(),
                            _buildInfoStat(
                              Icons.attach_money,
                              'Est. Ticket',
                              '\$${d.estimatedCost.toStringAsFixed(0)}',
                            ),
                            _buildVerticalDivider(),
                            _buildInfoStat(
                              Icons.star_half,
                              'Rating',
                              '${d.rating} Superb',
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // Overview / Description Section
                      Text(
                        'About this Destination',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          d.description,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),

                      SizedBox(height: 24),

                      // Key Highlights Grid
                      Text(
                        'Top Highlights & Activities',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: highlights.length,
                        itemBuilder: (context, index) {
                          var item = highlights[index];
                          return Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.15),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFE0F2F1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    item['icon'] as IconData,
                                    color: Color(0xFF00796B),
                                    size: 20,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item['title'] as String,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: Color(0xFF1E293B),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        item['subtitle'] as String,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 24),

                      // Photo Gallery Thumbnails
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Photo Gallery (${photos.length})',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          Text(
                            'Tap to view',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF00796B),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                      SizedBox(
                        height: 90,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: photos.length,
                          itemBuilder: (context, idx) {
                            return GestureDetector(
                              onTap: () {
                                _pageController.animateToPage(
                                  idx,
                                  duration: Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              },
                              child: Container(
                                margin: EdgeInsets.only(right: 10),
                                width: 120,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _currentImageIndex == idx
                                        ? Color(0xFF00796B)
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: buildSafeImage(photos[idx], fit: BoxFit.cover),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom Sticky Action Bar (Trip.com style booking/planning)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Cost',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '\$${d.estimatedCost.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 22,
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
                      ],
                    ),
                    Spacer(),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF00796B),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      icon: Icon(Icons.calendar_today, size: 18),
                      label: Text(
                        'Plan Trip Now',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () => _showPlanTripDialog(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoStat(IconData icon, String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Color(0xFF00796B), size: 22),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 36,
      width: 1,
      color: Colors.grey[200],
    );
  }
}
