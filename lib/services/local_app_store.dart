import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/item_report.dart';

class LocalAppStore extends ChangeNotifier {
  static const _reportsKey = 'findit.reports.v1';
  static const _claimsKey = 'findit.claims.v1';
  static const _profileKey = 'findit.profile.v1';
  static const _loadTimeout = Duration(seconds: 8);

  bool isLoading = false;
  String? errorMessage;
  List<ItemReport> reports = [];
  List<ClaimRequest> claims = [];
  StudentProfile profile = const StudentProfile();

  Future<void> load() async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final preferences = await SharedPreferences.getInstance().timeout(
        _loadTimeout,
      );
      final reportsJson = preferences.getString(_reportsKey);
      final claimsJson = preferences.getString(_claimsKey);
      final profileJson = preferences.getString(_profileKey);
      reports = reportsJson == null
          ? []
          : (jsonDecode(reportsJson) as List<Object?>)
                .map(
                  (entry) => ItemReport.fromJson(
                    Map<String, Object?>.from(entry! as Map),
                  ),
                )
                .toList();
      claims = claimsJson == null
          ? []
          : (jsonDecode(claimsJson) as List<Object?>)
                .map(
                  (entry) => ClaimRequest.fromJson(
                    Map<String, Object?>.from(entry! as Map),
                  ),
                )
                .toList();
      profile = profileJson == null
          ? const StudentProfile()
          : StudentProfile.fromJson(
              Map<String, Object?>.from(jsonDecode(profileJson) as Map),
            );
    } catch (error) {
      errorMessage = 'Could not load saved data: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retryLoad() => load();

  Future<void> addReport(ItemReport report) async {
    final nextReports = [report, ...reports];
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _reportsKey,
      jsonEncode(nextReports.map((item) => item.toJson()).toList()),
    );
    reports = nextReports;
    notifyListeners();
  }

  Future<void> addClaim(ClaimRequest claim) async {
    final nextClaims = [claim, ...claims];
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _claimsKey,
      jsonEncode(nextClaims.map((item) => item.toJson()).toList()),
    );
    claims = nextClaims;
    notifyListeners();
  }

  Future<void> saveProfile(StudentProfile nextProfile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_profileKey, jsonEncode(nextProfile.toJson()));
    profile = nextProfile;
    notifyListeners();
  }

  Future<void> clearProfile() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_profileKey);
    profile = const StudentProfile();
    notifyListeners();
  }
}
