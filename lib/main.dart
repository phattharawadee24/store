import 'package:flutter/material.dart';
import 'store.dart';

void main() => runApp(const GreenPointApp());

/// ----------------------- APP -----------------------
class GreenPointApp extends StatelessWidget {
  const GreenPointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenPoint',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: kGreen,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Sarabun',
      ),
      home: const HomeScreen(),
    );
  }
}

/// ----------------------- HOME SCREEN -----------------------
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _bottomIndex = 1; // Partner Store selected like screenshot
  int _tabIndex = 0; // 0 = รายชื่อร้าน, 1 = แผนที่
  String _selectedCategory = 'ทั้งหมด';
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = const [
    {'label': 'ทั้งหมด', 'icon': Icons.grid_view_rounded},
    {'label': 'คาเฟ่', 'icon': Icons.coffee_rounded},
    {'label': 'ร้านอาหาร', 'icon': Icons.restaurant_rounded},
    {'label': 'ช้อปปิ้ง', 'icon': Icons.shopping_bag_outlined},
  ];

  // รูปโปรไฟล์ผู้ใช้ แก้ไขได้จากปุ่มมุมขวาบน
  String profileImageUrl =
      'https://skyryedesign.com/wp-content/uploads/2025/05/88b943d7-db47-4ecd-a637-4524c5fb0b99-576x1024.jpeg';

  List<StoreModel> get _filteredStores {
    return sampleStores.where((s) {
      final matchesCategory =
          _selectedCategory == 'ทั้งหมด' || s.category == _selectedCategory;
      final matchesSearch = s.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return matchesCategory && matchesSearch && !s.featured;
    }).toList();
  }

  StoreModel? get _featuredStore {
    try {
      return sampleStores.firstWhere((s) => s.featured);
    } catch (_) {
      return null;
    }
  }

  void _openDetail(StoreModel store) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StoreDetailScreen(store: store)),
    );
  }

  void _editProfileImage() async {
    final controller = TextEditingController(text: profileImageUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ใส่ลิงก์รูปโปรไฟล์'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'https://www.instagram.com/p/DTpE9-nkQwo/',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => profileImageUrl = result);
    }
  }

  // Small reusable avatar widget for profile area and tests. Accepts an
  // external URL and falls back to an icon if URL is invalid or empty.
  Widget ProfileAvatar({required String imageUrl, double size = 36}) {
    final finite = size.isFinite;
    if (imageUrl.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: Colors.grey.shade200,
        child: const Icon(Icons.person, size: 18, color: Colors.grey),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Image.network(
          imageUrl,
          width: finite ? size : null,
          height: finite ? size : null,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => Container(
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(Icons.person, size: 18, color: Colors.grey),
            ),
          ),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: Colors.grey.shade100,
              child: const Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // We'll position the bottom navigation bar with Stack+Positioned so that
    // on web it is always anchored to the viewport bottom (avoids layout
    // issues where the Scaffold's bottomNavigationBar may not appear at the
    // bottom in some web layouts).
    const double navHeight = 74;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Main content column with bottom padding so content is not
            // covered by the bottom nav.
            Padding(
              padding: const EdgeInsets.only(bottom: navHeight),
              child: Column(
                children: [
                  _buildAppBar(),
                  _buildSearchBar(),
                  _buildCategoryChips(),
                  _buildTabs(),
                  Expanded(
                    child: _tabIndex == 0
                        ? _buildStoreList()
                        : const Center(
                            child: Text('🗺️ แผนที่ (Map view placeholder)'),
                          ),
                  ),
                ],
              ),
            ),

            // Bottom navigation bar anchored to screen bottom.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(height: navHeight, child: _buildBottomNav()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          const Icon(Icons.eco_rounded, color: kGreen, size: 30),
          const SizedBox(width: 8),
          const Text(
            'GreenPoint',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kGreen,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _editProfileImage,
            child: ProfileAvatar(imageUrl: profileImageUrl, size: 36),
          ),
          const SizedBox(width: 12),
          Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded, size: 26),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '1',
                    style: TextStyle(color: Colors.white, fontSize: 9),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.grey),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'ค้นหาร้านค้า, ประเภท, สถานที่...',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const Icon(Icons.tune, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final selected = _selectedCategory == cat['label'];
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat['label']),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? kGreen : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: selected ? kGreen : Colors.grey.shade300,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    cat['icon'],
                    size: 18,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cat['label'],
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _tabButton('รายชื่อร้าน', 0),
          const SizedBox(width: 24),
          _tabButton('แผนที่', 1),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _tabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _tabIndex = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              color: selected ? kGreen : Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          if (selected) Container(height: 3, width: 60, color: kGreen),
        ],
      ),
    );
  }

  Widget _buildStoreList() {
    final featured = _featuredStore;
    final stores = _filteredStores;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (featured != null &&
            (_selectedCategory == 'ทั้งหมด' ||
                featured.category == _selectedCategory))
          FeaturedStoreCard(
            store: featured,
            onDetail: () => _openDetail(featured),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Icon(Icons.groups_rounded, size: 20, color: kGreen),
            const SizedBox(width: 6),
            const Expanded(
              child: Text(
                'ร้านค้าที่ร่วมโครงการ GreenPoint',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const Text(
              'เรียงตาม: ใกล้สุด',
              style: TextStyle(color: Colors.grey),
            ),
            const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          ],
        ),
        const SizedBox(height: 12),
        if (stores.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(child: Text('ไม่พบร้านค้าในหมวดหมู่นี้')),
          )
        else
          ...stores.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StoreCard(store: s, onDetail: () => _openDetail(s)),
            ),
          ),
      ],
    );
  }

  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home_outlined, 'label': 'Home'},
      {'icon': Icons.storefront_outlined, 'label': 'Partner Store'},
      {'icon': Icons.qr_code_scanner_outlined, 'label': 'Scan'},
      {'icon': Icons.person_outline, 'label': 'Profile'},
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (i) {
          final selected = _bottomIndex == i;
          return GestureDetector(
            onTap: () => setState(() => _bottomIndex = i),
            child: Column(
              children: [
                Icon(
                  items[i]['icon'] as IconData,
                  color: selected ? kGreen : Colors.grey,
                  size: 26,
                ),
                const SizedBox(height: 4),
                Text(
                  items[i]['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: selected ? kGreen : Colors.grey,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
