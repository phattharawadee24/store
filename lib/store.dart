import 'package:flutter/material.dart';

const kGreen = Color(0xFF2E7D32);

/// ----------------------- MODEL -----------------------
class StoreModel {
  final String name;
  final String category; // คาเฟ่ / ร้านอาหาร / ช้อปปิ้ง
  final double rating;
  final int reviews;
  final double distanceKm;
  final int gpPoints;
  final int gpItems;
  final String imageUrl; // logo / profile image (ใส่ลิงก์เองได้)
  final bool verified;
  final bool featured;
  final List<String> tags;
  bool isFavorite;

  StoreModel({
    required this.name,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.distanceKm,
    required this.gpPoints,
    required this.gpItems,
    required this.imageUrl,
    this.verified = true,
    this.featured = false,
    this.tags = const [],
    this.isFavorite = false,
  });
}

/// ----------------------- SAMPLE DATA -----------------------
/// แก้ไข imageUrl ตรงนี้เพื่อใส่รูปร้านของคุณเอง
final List<StoreModel> sampleStores = [
  StoreModel(
    name: '11',
    category: 'คาเฟ่',
    rating: 4.8,
    reviews: 120,
    distanceKm: 116.4,
    gpPoints: 0,
    gpItems: 8,
    imageUrl:
        'https://images.unsplash.com/photo-1600952841320-db92ec4047ca?w=400',
    featured: true,
    tags: const ['ร้านที่คุณสนับสนุนมากที่สุด'],
  ),
  StoreModel(
    name: 'G1',
    category: 'คาเฟ่',
    rating: 4.3,
    reviews: 99,
    distanceKm: 116.5,
    gpPoints: 0,
    gpItems: 5,
    imageUrl:
        'https://images.unsplash.com/photo-1508061253366-f7da158b6d46?w=400',
    tags: const ['รักษ์โลก', 'Eco-Friendly', 'แก้วพกพา'],
  ),
  StoreModel(
    name: 'Light up cafe x Nimman',
    category: 'คาเฟ่',
    rating: 4.2,
    reviews: 22,
    distanceKm: 115.5,
    gpPoints: 0,
    gpItems: 3,
    imageUrl: '', // ปล่อยว่าง -> โชว์ไอคอนล็อกเหมือนตัวอย่าง
    tags: const ['รักษ์โลก', 'Eco-Friendly'],
  ),
  StoreModel(
    name: 'Green Bites',
    category: 'ร้านอาหาร',
    rating: 4.6,
    reviews: 58,
    distanceKm: 12.1,
    gpPoints: 15,
    gpItems: 2,
    imageUrl: 'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=400',
    tags: const ['อาหารคลีน'],
  ),
  StoreModel(
    name: 'Eco Mart',
    category: 'ช้อปปิ้ง',
    rating: 4.0,
    reviews: 14,
    distanceKm: 3.2,
    gpPoints: 40,
    gpItems: 1,
    imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400',
    tags: const ['ถุงผ้า'],
  ),
];

/// ----------------------- STORE IMAGE (network image / placeholder) -----------------------
/// ใช้ URL ที่ใส่มาแสดงรูป ถ้าว่างหรือโหลดไม่ได้จะโชว์ placeholder แทน
class StoreImage extends StatelessWidget {
  final String url;
  final double size;
  const StoreImage({super.key, required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    final finite = size.isFinite;

    if (url.isEmpty) {
      // Placeholder for locked/empty images. If size is infinite (used in
      // SliverAppBar flexible background), return an unconstrained container
      // so it can expand to available space.
      if (finite) {
        return Container(
          width: size,
          height: size,
          color: Colors.grey.shade200,
          child: Icon(
            Icons.lock_outline,
            color: Colors.grey.shade500,
            size: size * 0.4,
          ),
        );
      }
      return Container(
        color: Colors.grey.shade200,
        child: Center(
          child: Icon(
            Icons.lock_outline,
            color: Colors.grey.shade500,
            size: 40,
          ),
        ),
      );
    }

    return Image.network(
      url,
      width: finite ? size : null,
      height: finite ? size : null,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) {
        if (finite) {
          return Container(
            width: size,
            height: size,
            color: Colors.grey.shade200,
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.grey.shade500,
              size: size * 0.4,
            ),
          );
        }
        return Container(
          color: Colors.grey.shade200,
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.grey.shade500,
              size: 48,
            ),
          ),
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        if (finite) {
          return Container(
            width: size,
            height: size,
            color: Colors.grey.shade100,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return Container(
          color: Colors.grey.shade100,
          child: const Center(
            child: SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
    );
  }
}

/// ----------------------- FEATURED STORE CARD -----------------------
class FeaturedStoreCard extends StatefulWidget {
  final StoreModel store;
  final VoidCallback onDetail;
  const FeaturedStoreCard({
    super.key,
    required this.store,
    required this.onDetail,
  });

  @override
  State<FeaturedStoreCard> createState() => _FeaturedStoreCardState();
}

class _FeaturedStoreCardState extends State<FeaturedStoreCard> {
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.eco, size: 14, color: kGreen),
                const SizedBox(width: 4),
                Text(
                  store.tags.isNotEmpty ? store.tags.first : '',
                  style: const TextStyle(fontSize: 12, color: kGreen),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          store.name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified, color: kGreen, size: 20),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(
                          '${store.rating} | ${store.category} | ${store.distanceKm} km',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'แต้มสะสมจากร้านนี้',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  '${store.gpPoints} GP จาก ${store.gpItems} รายการ',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: Colors.grey),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: StoreImage(url: store.imageUrl, size: 100),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () =>
                          setState(() => store.isFavorite = !store.isFavorite),
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white,
                        child: Icon(
                          store.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 16,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: widget.onDetail,
              child: const Text('ดูรายละเอียด'),
            ),
          ),
        ],
      ),
    );
  }
}

/// ----------------------- STORE LIST CARD -----------------------
class StoreCard extends StatelessWidget {
  final StoreModel store;
  final VoidCallback onDetail;
  const StoreCard({super.key, required this.store, required this.onDetail});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(child: StoreImage(url: store.imageUrl, size: 60)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        store.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (store.verified) ...[
                      const SizedBox(width: 4),
                      const Icon(Icons.verified, color: kGreen, size: 16),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      '${store.rating} (${store.reviews} รีวิว) | ${store.category} | ${store.distanceKm} km',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: store.tags
                      .map(
                        (t) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF5EA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            t,
                            style: const TextStyle(fontSize: 10, color: kGreen),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(Icons.favorite_border, size: 18, color: Colors.grey),
              const SizedBox(height: 4),
              const Text(
                'แต้มจากร้านนี้',
                style: TextStyle(fontSize: 10, color: Colors.grey),
              ),
              Text(
                '${store.gpPoints} GP',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: kGreen,
                  side: const BorderSide(color: kGreen),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onDetail,
                child: const Text(
                  'ดูรายละเอียด',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ----------------------- STORE DETAIL SCREEN -----------------------
class StoreDetailScreen extends StatelessWidget {
  final StoreModel store;
  const StoreDetailScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: kGreen,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: StoreImage(
                url: store.imageUrl,
                size: double.infinity,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        store.name,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (store.verified) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.verified, color: kGreen, size: 22),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text('${store.rating} (${store.reviews} รีวิว)'),
                      const SizedBox(width: 12),
                      Text(
                        store.category,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${store.distanceKm} km',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: store.tags
                        .map(
                          (t) => Chip(
                            label: Text(t),
                            backgroundColor: const Color(0xFFEAF5EA),
                            labelStyle: const TextStyle(color: kGreen),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5EA),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'แต้มสะสมจากร้านนี้',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${store.gpPoints} GP',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: kGreen,
                          ),
                        ),
                        Text(
                          'จาก ${store.gpItems} รายการ',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'เกี่ยวกับร้านนี้',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ร้าน ${store.name} เข้าร่วมโครงการ GreenPoint เพื่อสนับสนุนการลดขยะ '
                    'และส่งเสริมพฤติกรรมรักษ์โลก ลูกค้าที่ใช้บริการจะได้รับแต้มสะสม GP '
                    'ทุกครั้งที่ทำตามเงื่อนไขของร้าน',
                    style: TextStyle(color: Colors.grey.shade700, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: kGreen,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('เช็คอินสำเร็จ!')),
                        );
                      },
                      child: const Text('เช็คอินที่ร้านนี้'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
