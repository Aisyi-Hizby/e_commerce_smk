import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'package:e_commerce/app/core/services/auth_service.dart';
import 'package:e_commerce/app/data/models/order_model.dart';

/// ViewModel riwayat pesanan pengguna dengan stream real-time.
class OrdersController extends GetxController {
  static const filterTabs = ['Semua', 'Diproses', 'Dikirim', 'Selesai'];

  final orders = <OrderModel>[].obs;
  final isLoading = true.obs;
  final selectedTab = 0.obs;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  @override
  void onInit() {
    super.onInit();
    initOrderStream();
  }

  @override
  void onClose() {
    _ordersSubscription?.cancel();
    super.onClose();
  }

  void initOrderStream({FirebaseFirestore? firestore, String? userId}) {
    isLoading.value = true;
    _ordersSubscription?.cancel();

    try {
      final db = firestore ?? FirebaseFirestore.instance;
      var currentUserId = userId ?? '';
      if (currentUserId.isEmpty && Get.isRegistered<AuthService>()) {
        currentUserId = AuthService.to.currentUserId.value;
      }

      if (currentUserId.isEmpty) {
        orders.clear();
        isLoading.value = false;
        return;
      }

      _ordersSubscription = db
          .collection('orders')
          .where('userId', isEqualTo: currentUserId)
          .snapshots()
          .listen(
            (snapshot) {
              final fetched = snapshot.docs
                  .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
                  .toList();
              fetched.sort((a, b) => b.createdAt.compareTo(a.createdAt));
              orders.assignAll(fetched);
              isLoading.value = false;
            },
            onError: (_) {
              isLoading.value = false;
            },
          );
    } catch (_) {
      orders.clear();
      isLoading.value = false;
    }
  }

  void selectTab(int index) {
    if (index >= 0 && index < filterTabs.length) {
      selectedTab.value = index;
    }
  }

  List<OrderModel> get filteredOrders {
    if (selectedTab.value == 0) {
      return orders;
    }
    final targetStatus = filterTabs[selectedTab.value];
    return orders
        .where(
          (order) => order.status.toLowerCase() == targetStatus.toLowerCase(),
        )
        .toList();
  }
}
