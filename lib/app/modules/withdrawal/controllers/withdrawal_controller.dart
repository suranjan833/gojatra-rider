import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/config/app_config.dart';
import '../../../data/services/rider_api_service.dart';
import '../../earnings/controllers/earnings_controller.dart';
import '../models/withdrawal_models.dart';

class WithdrawalController extends GetxController {
  final RiderApiService _api = RiderApiService.instance;

  final isLoading = true.obs;
  final isSavingPayout = false.obs;
  final isSubmitting = false.obs;
  final withdrawableBalance = 0.0.obs;
  final payoutAccount = const PayoutAccountInfo().obs;
  final withdrawals = <WithdrawalRecord>[].obs;
  final selectedPayoutMode = 'upi'.obs; // 'bank' | 'upi'
  final activeFormTab = 'bank'.obs; // 'bank' | 'upi'
  final showEditForm = false.obs;

  final holderNameController = TextEditingController();
  final bankNameController = TextEditingController();
  final accountNumberController = TextEditingController();
  final ifscController = TextEditingController();
  final upiController = TextEditingController();
  final amountController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    if (_api.authToken != null && _api.authToken!.isNotEmpty) {
      loadWithdrawalData();
    } else {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    holderNameController.dispose();
    bankNameController.dispose();
    accountNumberController.dispose();
    ifscController.dispose();
    upiController.dispose();
    amountController.dispose();
    super.onClose();
  }

  Future<void> loadWithdrawalData() async {
    isLoading.value = true;
    try {
      final res = await _api.getPayoutMethods();
      if (!res.success || res.data == null) return;

      withdrawableBalance.value =
          double.tryParse('${res.data!['withdrawable_balance'] ?? 0}') ?? 0.0;

      final accRaw = res.data!['payout_account'];
      if (accRaw is Map<String, dynamic>) {
        final acc = PayoutAccountInfo.fromJson(accRaw);
        payoutAccount.value = acc;
        holderNameController.text = acc.accountHolderName;
        bankNameController.text = acc.bankName;
        ifscController.text = acc.ifscCode;
        upiController.text = acc.upiId;

        if (acc.hasUpi && !acc.hasBank) {
          selectedPayoutMode.value = 'upi';
        } else if (acc.hasBank && !acc.hasUpi) {
          selectedPayoutMode.value = 'bank';
        } else {
          selectedPayoutMode.value = acc.preferredMode;
        }
        if (!acc.hasBank && !acc.hasUpi) {
          showEditForm.value = true;
        }
      }

      final wdrRaw = res.data!['withdrawals'];
      if (wdrRaw is List) {
        withdrawals.assignAll(
          wdrRaw
              .whereType<Map<String, dynamic>>()
              .map(WithdrawalRecord.fromJson)
              .toList(),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectPayoutMode(String mode) {
    HapticFeedback.selectionClick();
    selectedPayoutMode.value = mode;
  }

  void openFormTab(String tab) {
    HapticFeedback.selectionClick();
    activeFormTab.value = tab;
    showEditForm.value = true;
  }

  void setQuickAmount(double amount) {
    HapticFeedback.selectionClick();
    final clamped = amount > withdrawableBalance.value
        ? withdrawableBalance.value
        : amount;
    amountController.text =
        clamped > 0 ? clamped.toStringAsFixed(0) : '';
  }

  Future<void> saveBankAccount() async {
    final holder = holderNameController.text.trim();
    final bank = bankNameController.text.trim();
    final accNo = accountNumberController.text.replaceAll(RegExp(r'\s+'), '');
    final ifsc = ifscController.text.trim().toUpperCase();

    if (holder.isEmpty || bank.isEmpty || accNo.length < 9 || ifsc.length != 11) {
      AppConfig.showError(
        title: 'Invalid Bank Details'.tr,
        message: 'Enter valid Holder Name, Bank Name, Account Number & 11-char IFSC.'.tr,
      );
      return;
    }

    isSavingPayout.value = true;
    final res = await _api.savePayoutMethod(
      accountHolderName: holder,
      bankName: bank,
      accountNumber: accNo,
      ifscCode: ifsc,
      preferredMode: 'bank',
    );
    isSavingPayout.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Save Failed'.tr, message: res.message);
      return;
    }

    selectedPayoutMode.value = 'bank';
    showEditForm.value = false;
    await loadWithdrawalData();
    _syncEarningsController();
    AppConfig.showSuccess(
      title: 'Bank Linked'.tr,
      message: 'Bank account saved for withdrawals.'.tr,
    );
  }

  Future<void> saveUpiId() async {
    final upi = upiController.text.trim();
    if (!upi.contains('@') || upi.length < 5) {
      AppConfig.showError(
        title: 'Invalid UPI ID'.tr,
        message: 'Enter a valid UPI ID (e.g., captain@okicici).'.tr,
      );
      return;
    }

    isSavingPayout.value = true;
    final res = await _api.savePayoutMethod(
      upiId: upi,
      preferredMode: 'upi',
    );
    isSavingPayout.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Save Failed'.tr, message: res.message);
      return;
    }

    selectedPayoutMode.value = 'upi';
    showEditForm.value = false;
    await loadWithdrawalData();
    _syncEarningsController();
    AppConfig.showSuccess(
      title: 'UPI Linked'.tr,
      message: 'UPI ID saved for instant payouts.'.tr,
    );
  }

  Future<void> submitWithdrawal() async {
    final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
    final mode = selectedPayoutMode.value;
    final acc = payoutAccount.value;

    if (mode == 'bank' && !acc.hasBank) {
      openFormTab('bank');
      AppConfig.showWarning(
        title: 'Add Bank Account'.tr,
        message: 'Please save your Bank Account details first.'.tr,
      );
      return;
    }
    if (mode == 'upi' && !acc.hasUpi) {
      openFormTab('upi');
      AppConfig.showWarning(
        title: 'Add UPI ID'.tr,
        message: 'Please save your UPI ID first.'.tr,
      );
      return;
    }
    if (amt < 10) {
      AppConfig.showError(
        title: 'Invalid Amount'.tr,
        message: 'Minimum withdrawal amount is ₹10.'.tr,
      );
      return;
    }
    if (amt > withdrawableBalance.value) {
      AppConfig.showError(
        title: 'Insufficient Balance'.tr,
        message: 'Amount exceeds your withdrawable balance.'.tr,
      );
      return;
    }

    HapticFeedback.mediumImpact();
    isSubmitting.value = true;
    final res = await _api.requestWithdrawal(amount: amt, payoutMode: mode);
    isSubmitting.value = false;

    if (!res.success) {
      AppConfig.showError(title: 'Withdrawal Failed'.tr, message: res.message);
      return;
    }

    amountController.clear();
    await loadWithdrawalData();
    _syncEarningsController();
    AppConfig.showSuccess(
      title: 'Withdrawal Requested'.tr,
      message: '₹@amount payout request submitted.'
          .trParams({'amount': amt.toStringAsFixed(2)}),
    );
  }

  void _syncEarningsController() {
    if (Get.isRegistered<EarningsController>()) {
      Get.find<EarningsController>().fetchEarnings();
    }
  }
}
