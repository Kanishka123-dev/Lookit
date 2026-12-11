import 'package:flutter/material.dart';
import 'package:makkalcalendar/admob/admob_helper.dart';
import 'package:makkalcalendar/api_services/APIServices.dart';

class PremiumProvider extends ChangeNotifier {
  bool isPremium = false;
  bool isLoading = false;

  bool premiumStatusChecked = false;
  String? expiryDate;
  String? subscriptionStatus;
  int planMonths = 0;
  Future<void> fetchPremiumStatus() async {
    debugPrint('🔥 PREMIUM PROVIDER FETCH STARTED');

    if (isLoading) return;

    isLoading = true;
    premiumStatusChecked = false;
    notifyListeners();

    try {
      final result = await APIServices().getPremiumStatus();

      debugPrint('📦 PREMIUM PROVIDER RECEIVED: $result');

      if (result['success'] == true && result['data'] is Map) {
        final data = Map<String, dynamic>.from(result['data']);

        isPremium = data['is_premium'] == true;
        debugPrint('👑 CURRENT PREMIUM STATUS: $isPremium');
        debugPrint('👑 API PREMIUM VALUE: ${data['is_premium']}');
        AdMobHelper.updatePremiumStatus(isPremium);
        debugPrint('🎯 PREMIUM STATE STORED: $isPremium');
        planMonths = (data['plan_months'] as num?)?.toInt() ?? 0;
        expiryDate = data['expiry_date']?.toString();
        subscriptionStatus = data['subscription_status']?.toString();
        premiumStatusChecked = true;

        debugPrint('✅ PREMIUM PROVIDER isPremium: $isPremium');
        debugPrint('✅ PREMIUM PROVIDER planMonths: $planMonths');
      }
    } catch (e) {
      debugPrint('❌ PREMIUM PROVIDER ERROR: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void resetPremiumStatus() {
    isPremium = false;
    AdMobHelper.updatePremiumStatus(false);
    planMonths = 0;
    premiumStatusChecked = true;
    expiryDate = null;
    isLoading = false;
    subscriptionStatus = null;
    notifyListeners();
  }
}
