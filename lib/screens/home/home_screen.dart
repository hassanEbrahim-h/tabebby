import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/favorite_service.dart';
import '../admin/admin_dashboard_screen.dart';
import '../auth/login_screen.dart';
import '../booking/booking_screen.dart';
import '../booking/my_bookings_screen.dart';
import '../doctor/doctor_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final SupabaseClient supabase = Supabase.instance.client;
  final FavoriteService _favoriteService = FavoriteService();

  List<String> _favorites = [];

  String search = "";
  String selectedSpecialty = "الكل";

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    _favorites = await _favoriteService.getFavorites();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _toggleFavorite(String doctorId) async {

    if (_favorites.contains(doctorId)) {

      await _favoriteService.removeFavorite(doctorId);
      _favorites.remove(doctorId);

    } else {

      await _favoriteService.addFavorite(doctorId);
      _favorites.add(doctorId);

    }

    if (mounted) {
      setState(() {});
    }
  }

  final List<String> specialties = [
    "الكل",
    "باطنة",
    "قلب",
    "أطفال",
    "عظام",
    "جلدية",
    "عيون",
    "أسنان",
    "نساء وتوليد",
    "مخ وأعصاب",
    "أنف وأذن",
    "مسالك",
  ];

  final List<Map<String, dynamic>> doctors = [
    {
      "id": "1",
      "name": "د. يوسف خضر",
      "specialty": "باطنة",
      "address": "دسوق - شارع عبد العزيز",
      "price": 150,
      "rating": 4.9,
    },

    {
      "id": "2",
      "name": "د. إبراهيم إسحق",
      "specialty": "قلب",
      "address": "دسوق - شارع السينما",
      "price": 200,
      "rating": 4.8,
    },

    {
      "id": "3",
      "name": "د. أحمد نوار",
      "specialty": "عظام",
      "address": "دسوق - ميدان المحطة",
      "price": 200,
      "rating": 4.7,
    },

    {
      "id": "4",
      "name": "د. رضا القاضي",
      "specialty": "أطفال",
      "address": "دسوق",
      "price": 250,
      "rating": 4.9,
    },

    {
      "id": "5",
      "name": "د. محمد سعد الفقي",
      "specialty": "مخ وأعصاب",
      "address": "كفر الشيخ",
      "price": 300,
      "rating": 5.0,
    },

  ];

  List<Map<String, dynamic>> get filteredDoctors {

    return doctors.where((doctor) {

      final spec = selectedSpecialty == "الكل" ||
          doctor["specialty"] == selectedSpecialty;

      final text =
          doctor["name"]
              .toString()
              .toLowerCase()
              .contains(search.toLowerCase()) ||

              doctor["specialty"]
                  .toString()
                  .toLowerCase()
                  .contains(search.toLowerCase());

      return spec && text;

    }).toList();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      body: CustomScrollView(
        slivers: [

          SliverAppBar(
            expandedHeight: 170,
            pinned: true,
            backgroundColor: const Color(0xff125488),

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.all(20),

                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff125488),
                      Color(0xff062b4c),
                    ],
                  ),
                ),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [

                        Row(
                          children: [

                            IconButton(
                              icon: const Icon(
                                Icons.calendar_month,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MyBookingsScreen(),
                                  ),
                                );
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.admin_panel_settings,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AdminDashboardScreen(),
                                  ),
                                );
                              },
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.logout,
                                color: Colors.white,
                              ),
                              onPressed: () async {
                                await supabase.auth.signOut();

                                if (mounted) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  );
                                }
                              },
                            ),

                          ],
                        ),

                        const Text(
                          "طبيبي 🩺",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 15),

                    TextField(
                      textDirection: TextDirection.rtl,

                      onChanged: (value) {
                        setState(() {
                          search = value;
                        });
                      },

                      decoration: InputDecoration(
                        hintText: "ابحث عن دكتور",
                        filled: true,
                        fillColor: Colors.white,

                        prefixIcon: const Icon(Icons.search),

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,

              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(10),

                itemCount: specialties.length,

                itemBuilder: (context, index) {

                  final item = specialties[index];
                  final active = selectedSpecialty == item;

                  return GestureDetector(

                    onTap: () {
                      setState(() {
                        selectedSpecialty = item;
                      });
                    },

                    child: Container(

                      margin: const EdgeInsets.only(right: 8),

                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),

                      decoration: BoxDecoration(
                        color: active
                            ? const Color(0xff125488)
                            : Colors.white,

                        borderRadius: BorderRadius.circular(25),

                        border: Border.all(
                          color: const Color(0xff125488),
                        ),
                      ),

                      child: Text(
                        item,
                        style: TextStyle(
                          color: active
                              ? Colors.white
                              : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(15),

            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(

                    (context, index) {

                  final doctor = filteredDoctors[index];

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 15),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.all(15),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,

                        children: [

                          Row(
                            children: [

                              CircleAvatar(
                                radius: 30,
                                backgroundColor: const Color(0xff125488),

                                child: Text(
                                  doctor["name"]
                                      .replaceAll("د. ", "")
                                      .substring(0, 1),

                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 25,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 15),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,

                                  children: [

                                    Text(
                                      doctor["name"],
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    Text(
                                      doctor["specialty"],
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),

                                    Text(
                                      doctor["address"],
                                      style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(

                                onPressed: () {
                                  _toggleFavorite(
                                    doctor["id"].toString(),
                                  );
                                },

                                icon: Icon(

                                  _favorites.contains(
                                    doctor["id"].toString(),
                                  )
                                      ? Icons.favorite
                                      : Icons.favorite_border,

                                  color: Colors.red,

                                ),

                              ),

                            ],
                          ),

                          const SizedBox(height: 15),

                          Row(

                            mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                            children: [

                              Text(
                                "${doctor["price"]} جنيه",

                                style: const TextStyle(
                                  color: Color(0xff125488),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Row(
                                children: [

                                  Text(
                                    "${doctor["rating"]}",
                                  ),

                                  const Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                    size: 18,
                                  ),

                                ],
                              ),

                            ],
                          ),

                          const SizedBox(height: 15),

                          Row(
                            children: [

                              Expanded(

                                child: ElevatedButton(

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    const Color(0xff125488),
                                  ),

                                  onPressed: () {

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DoctorProfileScreen(
                                              doctor: doctor,
                                            ),
                                      ),
                                    );

                                  },

                                  child: const Text(
                                    "عرض الملف",
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              Expanded(

                                child: ElevatedButton(

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),

                                  onPressed: () {

                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => BookingScreen(
                                          doctor: doctor,
                                        ),
                                      ),
                                    );

                                  },

                                  child: const Text(
                                    "احجز",
                                    style: TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                            ],
                          ),

                        ],
                      ),
                    ),
                  );

                },

                childCount: filteredDoctors.length,

              ),
            ),
          ),

        ],
      ),
    );
  }

}