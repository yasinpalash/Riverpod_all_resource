import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(
  home: SantalHeritageCarousel(),
  debugShowCheckedModeBanner: false,
));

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
      "subtitle": "Explore the rich cultural heritage, traditions, and history of the Santal community.",
      "image": "https://images.unsplash.com/photo-1582719508461-905c673771fd?q=80&w=1000&auto=format&fit=crop"
    },
    {
      "title": "Santal Traditions & Lifestyle",
      "subtitle": "Discover customs, rituals, festivals, and everyday life of the Santal people.",
      "image": "https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=1000&auto=format&fit=crop"
    },
    {
      "title": "Art, Music & Identity",
      "subtitle": "Learn about Santal art forms, music, dance, and cultural expressions.",
      "image": "https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?q=80&w=1000&auto=format&fit=crop"
    },
  ];

  @override
  void initState() {
    super.initState();
    // Auto-slide logic
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        _currentIndex = (_currentIndex + 1) % carouselData.length;
      });
      _controller.animateToItem(
        _currentIndex,
        curve: Curves.easeOutQuart,
        duration: const Duration(milliseconds: 800),
      );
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

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light grey background
      appBar: AppBar(
        title: const Text("SANTAL HERITAGE",
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // Carousel Container
          SizedBox(
            height: 450, // Tall height for a "Hero" look
            child: CarouselView(
              controller: _controller,
              itemExtent: screenWidth * 0.85, // Shows a peek of next card
              shrinkExtent: 200,
              padding: const EdgeInsets.only(left: 16),
              children: carouselData.map((data) {
                return _buildHeroCard(data);
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // Custom Dot Indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(carouselData.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: _currentIndex == index ? 30 : 8,
                decoration: BoxDecoration(
                  color: _currentIndex == index ? const Color(0xFF8B4513) : Colors.grey.withOpacity(0.5),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background Image
          Image.network(
            data['image']!,
            fit: BoxFit.cover,
          ),

          // 2. Gradient Overlay (Darkens the bottom for text readability)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                  Colors.black.withOpacity(0.8),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // 3. Text Content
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
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data['subtitle']!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                // "Explore" Button
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B4513), // Earthy Brown
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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