import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// CUBIT = a small Bloc with no events. The state here is only true or false:
// are animations on? They are on until the user turns them off. Saved.
class AnimationCubit extends Cubit<bool> {
  AnimationCubit() : super(true) {
    _load();
  }

  static const _key = 'animations_on';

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