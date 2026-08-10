import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DoctorDashboardScreen extends StatefulWidget {
  final String doctorId;

  const DoctorDashboardScreen({
    super.key,
    required this.doctorId,
  });

  @override
  State<DoctorDashboardScreen> createState() =>
      _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState
    extends State<DoctorDashboardScreen> {

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> bookings = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {

      final data = await supabase
          .from('bookings')
          .select()
          .eq('doctor_id', widget.doctorId)
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          bookings =
          List<Map<String, dynamic>>.from(data);
          loading = false;
        });
      }

    } catch (e) {

      if (mounted) {
        setState(() {
          loading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
          ),
        );
      }
    }
  }

  Future<void> _updateBooking(
      String bookingId,
      String status,
      ) async {

    try {

      await supabase
          .from('bookings')
          .update({
        'status': status,
      })
          .eq('id', bookingId);

      await _loadBookings();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == 'approved'
                  ? 'تم قبول الحجز ✅'
                  : 'تم رفض الحجز ❌',
            ),
          ),
        );
      }

    } catch (e) {

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ: $e'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(

        title: const Text(
          'لوحة تحكم الدكتور',
        ),

        backgroundColor:
        const Color(0xff125488),

        foregroundColor:
        Colors.white,

      ),

      body: loading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : bookings.isEmpty

          ? const Center(
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [

            Icon(
              Icons.calendar_month,
              size: 70,
              color: Colors.grey,
            ),

            SizedBox(height: 15),

            Text(
              'لا توجد حجوزات حالياً',
              style: TextStyle(
                fontSize: 18,
                fontWeight:
                FontWeight.bold,
              ),
            ),

          ],
        ),
      )

          : RefreshIndicator(

        onRefresh: _loadBookings,

        child: ListView.builder(

          padding:
          const EdgeInsets.all(15),

          itemCount:
          bookings.length,

          itemBuilder:
              (context, index) {

            final booking =
            bookings[index];

            final status =
                booking['status']
                    ?.toString() ??
                    'pending';

            return Card(

              margin:
              const EdgeInsets.only(
                bottom: 15,
              ),

              elevation: 3,

              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  18,
                ),
              ),

              child: Padding(

                padding:
                const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.end,

                  children: [

                    Row(

                      children: [

                        const CircleAvatar(

                          radius: 25,

                          backgroundColor:
                          Color(0xff125488),

                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),

                        ),

                        const SizedBox(
                          width: 12,
                        ),

                        Expanded(

                          child: Column(

                            crossAxisAlignment:
                            CrossAxisAlignment.end,

                            children: [

                              Text(

                                booking[
                                'patient_name'
                                ] ??
                                    'مريض',

                                style:
                                const TextStyle(

                                  fontSize: 18,

                                  fontWeight:
                                  FontWeight.bold,

                                ),

                              ),

                              Text(

                                booking[
                                'patient_phone'
                                ] ??
                                    '',

                                style:
                                TextStyle(

                                  color:
                                  Colors.grey.shade600,

                                ),

                              ),

                            ],

                          ),

                        ),

                      ],

                    ),

                    const Divider(
                      height: 25,
                    ),

                    Row(

                      mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,

                      children: [

                        Text(
                          booking['day']
                              ?.toString() ??
                              '',
                        ),

                        Text(
                          booking['time']
                              ?.toString() ??
                              '',
                        ),

                      ],

                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Text(

                      'السعر: ${booking['price'] ?? 0} جنيه',

                      style:
                      const TextStyle(

                        color:
                        Color(0xff125488),

                        fontWeight:
                        FontWeight.bold,

                      ),

                    ),

                    const SizedBox(
                      height: 15,
                    ),

                    _statusWidget(status),

                    if (status == 'pending') ...[

                      const SizedBox(
                        height: 15,
                      ),

                      Row(

                        children: [

                          Expanded(

                            child:
                            ElevatedButton.icon(

                              onPressed: () {

                                _updateBooking(
                                  booking['id']
                                      .toString(),
                                  'approved',
                                );

                              },

                              icon:
                              const Icon(
                                Icons.check,
                                color:
                                Colors.white,
                              ),

                              label:
                              const Text(
                                'قبول',
                                style:
                                TextStyle(
                                  color:
                                  Colors.white,
                                ),
                              ),

                              style:
                              ElevatedButton.styleFrom(
                                backgroundColor:
                                Colors.green,
                              ),

                            ),

                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          Expanded(

                            child:
                            ElevatedButton.icon(

                              onPressed: () {

                                _updateBooking(
                                  booking['id']
                                      .toString(),
                                  'rejected',
                                );

                              },

                              icon:
                              const Icon(
                                Icons.close,
                                color:
                                Colors.white,
                              ),

                              label:
                              const Text(
                                'رفض',
                                style:
                                TextStyle(
                                  color:
                                  Colors.white,
                                ),
                              ),

                              style:
                              ElevatedButton.styleFrom(
                                backgroundColor:
                                Colors.red,
                              ),

                            ),

                          ),

                        ],

                      ),

                    ],

                  ],

                ),

              ),

            );

          },

        ),

      ),

    );

  }

  Widget _statusWidget(String status) {

    String text;
    Color color;
    IconData icon;

    switch (status) {

      case 'approved':

        text = 'تم قبول الحجز';
        color = Colors.green;
        icon = Icons.check_circle;

        break;

      case 'rejected':

        text = 'تم رفض الحجز';
        color = Colors.red;
        icon = Icons.cancel;

        break;

      default:

        text = 'في انتظار موافقة الدكتور';
        color = Colors.orange;
        icon = Icons.access_time;

    }

    return Container(

      width: double.infinity,

      padding:
      const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 10,
      ),

      decoration: BoxDecoration(

        color: color.withOpacity(0.1),

        borderRadius:
        BorderRadius.circular(12),

      ),

      child: Row(

        mainAxisAlignment:
        MainAxisAlignment.end,

        children: [

          Text(

            text,

            style: TextStyle(

              color: color,

              fontWeight:
              FontWeight.bold,

            ),

          ),

          const SizedBox(
            width: 8,
          ),

          Icon(
            icon,
            color: color,
          ),

        ],

      ),

    );
  }
}