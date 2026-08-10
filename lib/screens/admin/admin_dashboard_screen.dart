import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final _supabase = Supabase.instance.client;
  late TabController _tabController;
  List<Map<String, dynamic>> _bookings = [];
  List<Map<String, dynamic>> _doctors = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final bookings = await _supabase
          .from('bookings').select().order('created_at', ascending: false);
      final doctors = await _supabase
          .from('doctors').select().order('name');
      setState(() {
        _bookings = List<Map<String, dynamic>>.from(bookings);
        _doctors = List<Map<String, dynamic>>.from(doctors);
      });
    } catch (e) { debugPrint(e.toString()); }
    setState(() => _loading = false);
  }

  Future<void> _updateBooking(String id, String status) async {
    await _supabase.from('bookings').update({'status': status}).eq('id', id);
    _loadData();
  }

  Future<void> _toggleDoctor(String id, bool current) async {
    await _supabase.from('doctors').update({'available': !current}).eq('id', id);
    _loadData();
  }

  Future<void> _deleteDoctor(String id, String name) async {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('حذف الدكتور'),
      content: Text('هتحذف $name؟'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('لأ')),
        TextButton(onPressed: () async {
          Navigator.pop(context);
          await _supabase.from('doctors').delete().eq('id', id);
          _loadData();
        }, child: const Text('آه', style: TextStyle(color: Colors.red))),
      ],
    ));
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'confirmed': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _statusText(String? status) {
    switch (status) {
      case 'confirmed': return 'مؤكد ✅';
      case 'rejected': return 'مرفوض ❌';
      default: return 'انتظار ⏳';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة الأدمن 👑'),
        backgroundColor: const Color(0xFF1a4f7a),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: 'الحجوزات (${_bookings.length})'),
            Tab(text: 'الأطباء (${_doctors.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
        controller: _tabController,
        children: [_buildBookings(), _buildDoctors()],
      ),
    );
  }

  Widget _buildBookings() {
    if (_bookings.isEmpty) return const Center(child: Text('لا توجد حجوزات'));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _bookings.length,
      itemBuilder: (_, i) {
        final b = _bookings[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor(b['status']).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _statusColor(b['status'])),
                      ),
                      child: Text(_statusText(b['status']),
                          style: TextStyle(color: _statusColor(b['status']), fontSize: 12)),
                    ),
                    Text(b['doctor_name'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 8),
                Text('📅 ${b['day']} — ${b['time']}', textAlign: TextAlign.right),
                Text('💰 ${b['price']} جنيه', textAlign: TextAlign.right),
                const SizedBox(height: 10),
                if (b['status'] == 'pending' || b['status'] == null)
                  Row(children: [
                    Expanded(child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => _updateBooking(b['id'], 'rejected'),
                      child: const Text('رفض ❌', style: TextStyle(color: Colors.white)),
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      onPressed: () => _updateBooking(b['id'], 'confirmed'),
                      child: const Text('تأكيد ✅', style: TextStyle(color: Colors.white)),
                    )),
                  ]),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDoctors() {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _doctors.length,
      itemBuilder: (_, i) {
        final doc = _doctors[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            title: Text(doc['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(doc['specialty'] ?? ''),
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF1a4f7a),
              child: Icon(Icons.person, color: Colors.white),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: doc['available'] == true,
                  activeColor: Colors.green,
                  onChanged: (_) => _toggleDoctor(doc['id'], doc['available'] == true),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteDoctor(doc['id'], doc['name']),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}