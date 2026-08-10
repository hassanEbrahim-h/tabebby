import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteService {
  final _supabase = Supabase.instance.client;

  Future<List<String>> getFavorites() async {
    final user = _supabase.auth.currentUser;

    if (user == null) return [];

    final data = await _supabase
        .from('favorites')
        .select('doctor_id')
        .eq('user_id', user.id);

    return data.map<String>((e) => e['doctor_id'].toString()).toList();
  }

  Future<void> addFavorite(String doctorId) async {
    final user = _supabase.auth.currentUser;

    if (user == null) return;

    await _supabase.from('favorites').insert({
      'user_id': user.id,
      'doctor_id': doctorId,
    });
  }

  Future<void> removeFavorite(String doctorId) async {
    final user = _supabase.auth.currentUser;

    if (user == null) return;

    await _supabase
        .from('favorites')
        .delete()
        .eq('user_id', user.id)
        .eq('doctor_id', doctorId);
  }
}