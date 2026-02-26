// widgets/banner_widget.dart
// Promotional banner shown in the collapsible SliverAppBar background.

import 'package:flutter/material.dart';

class BannerWidget extends StatefulWidget {
  const BannerWidget({super.key});

  @override
  State<BannerWidget> createState() => _BannerWidgetState();
}

class _BannerWidgetState extends State<BannerWidget> {
  final PageController _pageController = PageController();
  int _current = 0;

  final List<_BannerData> _banners = const [
    _BannerData(
      'Big Sale 🎉',
      'Up to 70% off on electronics',
      Color(0xFFFF6B35),
      Icons.flash_on,
    ),
    _BannerData(
      'New Arrivals 👗',
      'Fresh fashion styles just dropped',
      Color(0xFF6C63FF),
      Icons.shopping_bag,
    ),
    _BannerData(
      'Free Shipping 🚚',
      'On orders above \$50',
      Color(0xFF00BFA6),
      Icons.local_shipping,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (i) => setState(() => _current = i),
          itemCount: _banners.length,
          itemBuilder: (_, i) => _BannerSlide(data: _banners[i]),
        ),
        Positioned(
          bottom: 8,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _banners.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _current == i ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _current == i ? Colors.white : Colors.white54,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerSlide extends StatelessWidget {
  final _BannerData data;

  const _BannerSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: data.color,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  data.subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Shop Now',
                    style: TextStyle(
                        color: data.color, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          Icon(data.icon, size: 80, color: Colors.white24),
        ],
      ),
    );
  }
}

class _BannerData {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _BannerData(this.title, this.subtitle, this.color, this.icon);
}
