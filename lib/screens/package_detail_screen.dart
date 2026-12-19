import 'package:flutter/material.dart';
import '../models/tour_package.dart';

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

class PackageDetailScreen extends StatefulWidget {
  final TourPackage package;
  final Function(TourPackage) onSelectPackage;

  const PackageDetailScreen({
    super.key,
    required this.package,
    required this.onSelectPackage,
  });

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  // Generate structured day-by-day itinerary breakdown from highlights text
  List<Map<String, String>> _parseItinerary() {
    List<String> lines = widget.package.highlights.split('\n');
    List<Map<String, String>> itinerary = [];

    for (String line in lines) {
      if (line.trim().isEmpty) continue;
      if (line.toLowerCase().startsWith('day')) {
        int colonIdx = line.indexOf(':');
        if (colonIdx != -1) {
          String dayTitle = line.substring(0, colonIdx).trim();
          String dayDesc = line.substring(colonIdx + 1).trim();
          itinerary.add({
            'title': dayTitle,
            'description': dayDesc,
          });
        } else {
          itinerary.add({
            'title': 'Day ${itinerary.length + 1}',
            'description': line.trim(),
          });
        }
      } else if (!line.toLowerCase().contains('includes')) {
        itinerary.add({
          'title': 'Highlight',
          'description': line.trim(),
        });
      }
    }

    if (itinerary.isEmpty) {
      itinerary = [
        {
          'title': 'Day 1',
          'description': 'Arrival & check-in, guided tour of starting location.',
        },
        {
          'title': 'Day 2',
          'description': 'Full day exploration of key attractions & heritage sites.',
        },
        {
          'title': 'Day 3',
          'description': 'Scenic travel & adventure activities.',
        },
      ];
    }

    return itinerary;
  }

  // Get photo list for package
  List<String> _getPhotos() {
    String mainAsset = widget.package.imageUrl.isNotEmpty
        ? widget.package.imageUrl
        : 'images/Unawatuna.webp';

    String title = widget.package.title.toLowerCase();
    String route = widget.package.routeSummary.toLowerCase();

    if (title.contains('cultural') || route.contains('sigiriya') || route.contains('anuradhapura')) {
      return [
        mainAsset,
        'images/Anuradhapura.jpeg',
        'images/Sigiriya.jpeg',
        'images/Dambulla.jpeg',
      ];

    } else if (title.contains('island') || title.contains('highlights')) {
      return [
        mainAsset,
        'images/ToothRelic.webp',
        'images/E2.jpeg',
        'images/G2.jpeg',
        'images/Y2.jpeg',
      ];

    } else if (title.contains('hill') || route.contains('ella') || route.contains('kandy')) {
      return [
        mainAsset,
        'images/E1.jpeg',
        'images/Ninearch.jpeg',
        'images/ToothRelic.jpeg',
      ];
    } else if (title.contains('south') || route.contains('unawatuna')) {
      return [
        mainAsset,
        'images/Mirissa.jpeg',
        'images/Galle.jpeg',
        'images/Y1.jpeg',
      ];

    } else if (title.contains('udawalawe') || title.contains('yala') || route.contains('udawalawe') || route.contains('yala')) {
      return [
        mainAsset,
        'images/Udawalawa.jpeg',
        'images/Y2.jpeg',
      ];

    } else if (title.contains('beach') || title.contains('mirissa') ||title.contains('whale') || route.contains('hikkaduwa') || route.contains('mirissa')) {
      return [
        mainAsset,
        'images/M2.jpeg',
        'images/Whales.jpeg',
        'images/Turtle.jpeg',
      ];

    } else {

      return [
        mainAsset,
        'images/U2.jpeg',
        'images/Yala2.jpeg',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    TourPackage pkg = widget.package;
    List<Map<String, String>> itinerary = _parseItinerary();
    List<String> photos = _getPhotos();

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Hero App Bar with Cover Photo
              SliverAppBar(
                expandedHeight: 280,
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
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      buildSafeImage(photos[0], fit: BoxFit.cover),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.3),
                              Colors.transparent,
                              Colors.black.withOpacity(0.8),
                            ],
                            stops: [0.0, 0.4, 1.0],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Color(0xFF00796B),
                                borderRadius: BorderRadius.circular(20),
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
                            SizedBox(height: 6),
                            Text(
                              pkg.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Package Details Body
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 90),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Summary Card
                      Container(
                        padding: EdgeInsets.all(16),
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
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.route, color: Color(0xFF00796B)),
                                SizedBox(width: 8),
                                Text(
                                  'Route: ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    pkg.routeSummary,
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildFeatureItem(Icons.hotel, 'Accommodation', 'Included'),
                                _buildFeatureItem(Icons.directions_bus, 'Transport', 'AC Vehicle'),
                                _buildFeatureItem(Icons.person, 'Tour Guide', 'English Speaking'),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // Day-by-Day Itinerary Timeline
                      Text(
                        'Tour Itinerary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: itinerary.length,
                        itemBuilder: (context, index) {
                          var item = itinerary[index];
                          return Container(
                            margin: EdgeInsets.only(bottom: 12),
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey.withOpacity(0.15),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFE0F2F1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    item['title']!,
                                    style: TextStyle(
                                      color: Color(0xFF00796B),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item['description']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 24),

                      // Included Services Checklist
                      Text(
                        'What\'s Included',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          children: [
                            _buildInclusionTile('Private AC car/van transport throughout the trip', true),
                            _buildInclusionTile('Hotel accommodations with daily breakfast', true),
                            _buildInclusionTile('Professional English speaking driver/guide', true),
                            _buildInclusionTile('Entry tickets & entrance fees to attractions', true),
                            _buildInclusionTile('Personal expenditure & tips', false),
                          ],
                        ),
                      ),

                      SizedBox(height: 24),

                      // Photo Gallery
                      Text(
                        'Tour Photos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 12),
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: photos.length,
                          itemBuilder: (context, idx) {
                            return Container(
                              margin: EdgeInsets.only(right: 10),
                              width: 140,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: buildSafeImage(photos[idx], fit: BoxFit.cover),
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

          // Bottom Booking Action Bar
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
                          'Price per person',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                        Row(
                          children: [
                            Text(
                              '\$${pkg.pricePerPerson.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF00796B),
                              ),
                            ),
                            Text(
                              ' / person',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF00796B),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onSelectPackage(pkg);
                      },
                      child: Text(
                        'Select Package',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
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

  Widget _buildFeatureItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Color(0xFF00796B), size: 20),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildInclusionTile(String text, bool isIncluded) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            isIncluded ? Icons.check_circle : Icons.cancel,
            color: isIncluded ? Color(0xFF00796B) : Colors.redAccent,
            size: 18,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isIncluded ? Color(0xFF334155) : Colors.grey[600],
                decoration: isIncluded ? null : TextDecoration.lineThrough,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
