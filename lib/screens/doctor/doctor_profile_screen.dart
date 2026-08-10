import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../booking/booking_screen.dart';

class DoctorProfileScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;
  const DoctorProfileScreen({super.key, required this.doctor});

  @override
  State<DoctorProfileScreen> createState() => _DoctorProfileScreenState();
}

class _DoctorProfileScreenState extends State<DoctorProfileScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _reviews = [];
  bool _isFavorite = false;
  final _commentController = TextEditingController();
  int _selectedRating = 5;

  @override
  void initState() {
    super.initState();
    _loadReviews();
    _checkFavorite();
  }

  Future<void> _loadReviews() async {
    try {
      final res = await _supabase
          .from('reviews')
          .select()
          .eq('doctor_id', widget.doctor['id'])
          .order('created_at', ascending: false);
      setState(() => _reviews = List<Map<String, dynamic>>.from(res));
    } catch (e) { debugPrint(e.toString()); }
  }

  Future<void> _checkFavorite() async {
    try {
      final user = _supabase.auth.currentUser;
      final res = await _supabase.from('favorites').select()
          .eq('user_id', user!.id).eq('doctor_id', widget.doctor['id']);
      setState(() => _isFavorite = res.isNotEmpty);
    } catch (e) { debugPrint(e.toString()); }
  }

  Future<void> _toggleFavorite() async {
    try {
      final user = _supabase.auth.currentUser;
      if (_isFavorite) {
        await _supabase.from('favorites').delete()
            .eq('user_id', user!.id).eq('doctor_id', widget.doctor['id']);
      } else {
        await _supabase.from('favorites').insert(
            {'user_id': user!.id, 'doctor_id': widget.doctor['id']});
      }
      setState(() => _isFavorite = !_isFavorite);
    } catch (e) { debugPrint(e.toString()); }
  }

  Future<void> _addReview() async {
    if (_commentController.text.trim().isEmpty) return;
    try {
      final user = _supabase.auth.currentUser;
      await _supabase.from('reviews').insert({
        'doctor_id': widget.doctor['id'],
        'user_id': user!.id,
        'user_name': user.email,
        'rating': _selectedRating,
        'comment': _commentController.text.trim(),
      });
      _commentController.clear();
      _loadReviews();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إضافة تقييمك ✅')));
    } catch (e) { debugPrint(e.toString()); }
  }

  void _call() async {
    final phone = widget.doctor['phone'];
    if (phone == null || phone == '') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('رقم الهاتف غير متاح')));
      return;
    }
    await launchUrl(Uri.parse('tel:$phone'));
  }

  void _whatsapp() async {
    final phone = widget.doctor['phone'];
    if (phone == null || phone == '') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('واتساب غير متاح')));
      return;
    }
    await launchUrl(Uri.parse('https://wa.me/2$phone'));
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    return Scaffold(
      backgroundColor: const Color(0xFFf8fafc),
      appBar: AppBar(
        title: Text(doc['name']),
        backgroundColor: const Color(0xFF1a4f7a),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border,
                color: _isFavorite ? Colors.red : Colors.white),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF1a4f7a), Color(0xFF0d3155)]),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                  const SizedBox(height: 15),
                  Text(doc['name'], style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(doc['specialty'] ?? '', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _statChip('${doc['price']} ج', Icons.attach_money),
                      const SizedBox(width: 10),
                      _statChip('${doc['rating']} ⭐', Icons.star),
                      const SizedBox(width: 10),
                      _statChip(doc['available'] == true ? 'متاح' : 'غير متاح',
                          doc['available'] == true ? Icons.check_circle : Icons.cancel),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Action buttons
                  Row(
                    children: [
                      Expanded(child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        icon: const Icon(Icons.phone, color: Colors.white),
                        label: const Text('اتصال', style: TextStyle(color: Colors.white)),
                        onPressed: _call,
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                        icon: const Icon(Icons.message, color: Colors.white),
                        label: const Text('واتساب', style: TextStyle(color: Colors.white)),
                        onPressed: _whatsapp,
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a4f7a)),
                        icon: const Icon(Icons.calendar_month, color: Colors.white),
                        label: const Text('احجز', style: TextStyle(color: Colors.white)),
                        onPressed: doc['available'] == true ? () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(doctor: doc)));
                        } : null,
                      )),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Info
                  const Text('بيانات الدكتور', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ListTile(leading: const Icon(Icons.location_on, color: Colors.red), title: Text(doc['location'] ?? '')),
                          if (doc['phone'] != null && doc['phone'] != '')
                            ListTile(leading: const Icon(Icons.phone, color: Colors.green), title: Text(doc['phone'])),
                          if (doc['bio'] != null && doc['bio'] != '')
                            ListTile(leading: const Icon(Icons.info, color: Colors.blue), title: Text(doc['bio'])),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Add Review
                  const Text('التقييمات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('أضف تقييمك', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: List.generate(5, (i) => IconButton(
                              icon: Icon(Icons.star, color: i < _selectedRating ? Colors.amber : Colors.grey),
                              onPressed: () => setState(() => _selectedRating = i + 1),
                            )),
                          ),
                          TextField(
                            controller: _commentController,
                            textDirection: TextDirection.rtl,
                            maxLines: 2,
                            decoration: InputDecoration(
                              hintText: 'اكتب تعليقك...',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1a4f7a)),
                            onPressed: _addReview,
                            child: const Text('إرسال', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Reviews List
                  ..._reviews.map((r) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(children: List.generate(r['rating'] ?? 0, (_) => const Icon(Icons.star, color: Colors.amber, size: 16))),
                              Text(r['user_name'] ?? 'مجهول', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(r['comment'] ?? '', textAlign: TextAlign.right),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
      child: Row(children: [Icon(icon, color: Colors.white, size: 16), const SizedBox(width: 4), Text(text, style: const TextStyle(color: Colors.white, fontSize: 12))]),
    );
  }
}