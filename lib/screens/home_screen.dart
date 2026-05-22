import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  // Helper method to dynamically calculate the time-of-day greeting for you
  String _getGreetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning, Tejas';
    } else if (hour < 17) {
      return 'Good afternoon, Tejas';
    } else {
      return 'Good evening, Tejas';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    _getGreetingText(),
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)
                ),
                IconButton(
                    icon: const Icon(Icons.more_vert, color: Color(0xFFE63946)),
                    onPressed: () {}
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildCarouselRow('Top Picks for You', [
            _MediaItemData('Bermuda Triangle', 'Trending with Karan Aujla Fans', const Color(0xFF1D5D83)),
            _MediaItemData('Heavy Rotation', 'Made for You', const Color(0xFFF4A261)),
          ]),
          const SizedBox(height: 16),
          _buildCarouselRow('Recently Played', [
            _MediaItemData('Recent Album 1', 'Guitar Track', const Color(0xFF8338EC)),
            _MediaItemData('Recent Album 2', 'Backing Session', const Color(0xFF06D6A0)),
          ]),
        ],
      ),
    );
  }

  Widget _buildCarouselRow(String title, List<_MediaItemData> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // Fixed: Changed to .only to correctly support both horizontal and bottom parameters together
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0),
          child: Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
          ),
        ),
        SizedBox(
          height: 240,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                width: 240,
                margin: const EdgeInsets.only(right: 16.0),
                decoration: BoxDecoration(
                  color: item.backgroundColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      item.title,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MediaItemData {
  final String title;
  final String subtitle;
  final Color backgroundColor;
  _MediaItemData(this.title, this.subtitle, this.backgroundColor);
}