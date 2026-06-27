import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  static const _profileKey = 'user_profile';

  UserProfile _profile = const UserProfile();

  UserProfile get profile => _profile;

  bool get onboardingCompleted => _profile.onboardingCompleted;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedProfile = prefs.getString(_profileKey);
    if (savedProfile == null) {
      return;
    }

    try {
      _profile = UserProfile.fromJson(savedProfile);
    } catch (_) {
      _profile = const UserProfile();
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    _profile = profile;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, profile.toJson());
  }

  Future<void> resetProfile() async {
    _profile = const UserProfile();
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }
}
