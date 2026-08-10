import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final supabase = Supabase.instance.client;

  List bookings = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  Future<void> loadBookings() async {
    final user = supabase.auth.currentUser;

    final data = await supabase
        .from("bookings")
        .select()
        .eq("user_id", user!.id)
        .order("created_at", ascending: false);

    setState(() {
      bookings = data;
      loading = false;
    });
  }

  Color statusColor(String status) {
    switch (status) {
      case "approved":
        return Colors.green;
      case "rejected":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String statusText(String status) {
    switch (status) {
      case "approved":
        return "تم قبول الحجز";
      case "rejected":
        return "تم رفض الحجز";
      default:
        return "قيد الانتظار";
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("حجوزاتي"),
        backgroundColor: const Color(0xff125488),
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : bookings.isEmpty
          ? const Center(
        child: Text(
          "لا توجد حجوزات",
          style: TextStyle(fontSize: 18),
        ),
      )
          : RefreshIndicator(
        onRefresh: loadBookings,
        child: ListView.builder(
          padding: const EdgeInsets.all(15),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 15),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [

                    Text(
                      booking["doctor_name"],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      booking["specialty"],
                      style: TextStyle(
                        color: Colors.grey.shade700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [

                        Text(
                          "${booking["price"]} جنيه",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xff125488),
                          ),
                        ),

                        Text(
                          "${booking["day"]} - ${booking["time"]}",
                        ),

                      ],
                    ),

                    const SizedBox(height: 15),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor(
                          booking["status"],
                        ).withOpacity(.15),
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          statusText(
                            booking["status"],
                          ),
                          style: TextStyle(
                            color: statusColor(
                              booking["status"],
                            ),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}