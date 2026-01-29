import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_slider_drawer/flutter_slider_drawer.dart';

void main() => runApp(const MaterialApp(
      home: SantalHeritageHome(),
      debugShowCheckedModeBanner: false,
    ));

class SantalHeritageHome extends StatefulWidget {
  const SantalHeritageHome({super.key});

  @override
  State<SantalHeritageHome> createState() => _SantalHeritageHomeState();
}

class _SantalHeritageHomeState extends State<SantalHeritageHome> {
  // Key to control the slider drawer
  final GlobalKey<SliderDrawerState> _sliderDrawerKey =
      GlobalKey<SliderDrawerState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SliderDrawer(
          key: _sliderDrawerKey,

          // 1. The Menu (Drawer)
          slider: _AppSliderMenu(),
          // 2. The Main Body Content
          child: const SantalHeritageCarousel(),
        ),
      ),
    );
  }
}

/// The Main Carousel Content
class SantalHeritageCarousel extends StatefulWidget {
  const SantalHeritageCarousel({super.key});

  @override
  State<SantalHeritageCarousel> createState() => _SantalHeritageCarouselState();
}

class _SantalHeritageCarouselState extends State<SantalHeritageCarousel> {
  final CarouselController _controller = CarouselController();
  int _currentIndex = 0;
  Timer? _timer;

  final List<Map<String, String>> carouselData = [
    {
      "title": "Welcome to Santal Cultural Heritage",
      "subtitle":
          "Explore the rich cultural heritage, traditions, and history of the Santal community.",
      "image":
          "https://images.unsplash.com/photo-1582719508461-905c673771fd?q=80&w=1000&auto=format&fit=crop"
    },
    {
      "title": "Santal Traditions & Lifestyle",
      "subtitle":
          "Discover customs, rituals, festivals, and everyday life of the Santal people.",
      "image":
          "https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=1000&auto=format&fit=crop"
    },
    {
      "title": "Art, Music & Identity",
      "subtitle":
          "Learn about Santal art forms, music, dance, and cultural expressions.",
      "image":
          "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1000&auto=format&fit=crop"
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % carouselData.length;
        });
        _controller.animateToItem(
          _currentIndex,
          curve: Curves.easeOutQuart,
          duration: const Duration(milliseconds: 800),
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      color: const Color(0xFFF5F5F5),
      child: Column(
        children: [
          const SizedBox(height: 20),
          SizedBox(
            height: 450,
            child: CarouselView(
              controller: _controller,
              itemExtent: screenWidth * 0.85,
              shrinkExtent: 200,
              padding: const EdgeInsets.only(left: 16),
              children:
                  carouselData.map((data) => _buildHeroCard(data)).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(carouselData.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: _currentIndex == index ? 30 : 8,
                decoration: BoxDecoration(
                  color: _currentIndex == index
                      ? const Color(0xFF8B4513)
                      : Colors.grey.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard(Map<String, String> data) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(data['image']!, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['title']!.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  data['subtitle']!,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.9), fontSize: 14),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B4513),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Explore Now"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The Drawer/Slider Menu Widget
class _AppSliderMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.brown.shade800, // Background of the slider
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.transparent),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.account_balance, color: Colors.white),
                ),
                SizedBox(height: 15),
                Text(
                  'Heritage Menu',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          _drawerItem(Icons.info_outline, 'About Project'),
          _drawerItem(Icons.landscape, 'Plainland Santal'),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: const Icon(Icons.collections, color: Colors.white70),
              title: const Text('Collections',
                  style: TextStyle(color: Colors.white)),
              childrenPadding: const EdgeInsets.only(left: 20),
              iconColor: Colors.white,
              collapsedIconColor: Colors.white70,
              children: [
                _drawerItem(Icons.arrow_right, 'Cultural Items'),
                _drawerItem(Icons.arrow_right, 'Educational'),
                _drawerItem(Icons.arrow_right, 'Livelihood Tools'),
                _drawerItem(Icons.arrow_right, 'Spiritual Objects'),
              ],
            ),
          ),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              leading: const Icon(Icons.camera_roll, color: Colors.white70),
              title: const Text('Exhibitions',
                  style: TextStyle(color: Colors.white)),
              childrenPadding: const EdgeInsets.only(left: 20),
              iconColor: Colors.white,
              collapsedIconColor: Colors.white70,
              children: [
                _drawerItem(Icons.photo_library, 'Photo Gallery'),
                _drawerItem(Icons.audiotrack, 'Audio Archive'),
                _drawerItem(Icons.video_library, 'Video Archive'),
                _drawerItem(Icons.menu_book, 'Books & Manuscripts'),
              ],
            ),
          ),
          _drawerItem(Icons.newspaper, 'News'),
          _drawerItem(Icons.event, 'Events'),
          _drawerItem(Icons.contact_mail, 'Contact'),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: () {},
    );
  }
}
