import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// CUBIT = a small Bloc with no events. The state here is only true or false:
// is vibration on? It is on until the user turns it off. The choice is saved.
class VibrationCubit extends Cubit<bool> {
  VibrationCubit() : super(true) {
    _load();
  }

  static const _key = 'vibration_on';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    emit(prefs.getBool(_key) ?? true);
  }

  Future<void> setOn(bool on) async {
    // Move the switch at once, then save.
    emit(on);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, on);
  }
}