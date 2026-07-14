import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final themeColor = const Color(0xFF0F4C81);

    final currentUser = authProvider.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Đơn Thuê', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          centerTitle: true,
          backgroundColor: themeColor,
        ),
        body: const Center(
          child: Text('Vui lòng đăng nhập để xem đơn hàng'),
        ),
      );
    }

    // Lọc đơn tôi thuê (Renter) và đơn cho thuê (Lender)
    final renterOrders = orderProvider.orders.where((o) => o.renterId == currentUser.uid).toList();
    final lenderOrders = orderProvider.orders.where((o) => o.lenderId == currentUser.uid).toList();

    return DefaultTabController(
      key: ValueKey(orderProvider.selectedSubTabIndex),
      initialIndex: orderProvider.selectedSubTabIndex,
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        appBar: AppBar(
          title: const Text('Quản Lý Đơn Thuê', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          centerTitle: true,
          backgroundColor: themeColor,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            tabs: [
              Tab(text: 'Đơn tôi thuê'),
              Tab(text: 'Yêu cầu cho thuê'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Đơn tôi thuê
            RefreshIndicator(
              onRefresh: () => orderProvider.fetchOrders(),
              color: themeColor,
              child: _buildOrderList(
                context,
                renterOrders,
                isLenderTab: false,
                orderProvider: orderProvider,
                themeColor: themeColor,
              ),
            ),

            // Tab 2: Yêu cầu cho thuê xe của tôi
            RefreshIndicator(
              onRefresh: () => orderProvider.fetchOrders(),
              color: themeColor,
              child: _buildOrderList(
                context,
                lenderOrders,
                isLenderTab: true,
                orderProvider: orderProvider,
                themeColor: themeColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(
      BuildContext context,
      List<OrderModel> orderList, {
        required bool isLenderTab,
        required OrderProvider orderProvider,
        required Color themeColor,
      }) {
    if (orderList.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height - kToolbarHeight - kBottomNavigationBarHeight - 160,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: themeColor.withAlpha(15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  color: themeColor.withAlpha(150),
                  size: 72,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Chưa có đơn thuê nào',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isLenderTab
                    ? 'Bạn chưa có yêu cầu đặt thuê xe nào từ khách hàng gửi đến.'
                    : 'Bạn chưa tạo đơn đặt xe nào. Hãy chọn xe yêu thích tại Trang chủ và gửi yêu cầu thuê ngay!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade500,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orderList.length,
      itemBuilder: (context, index) {
        final order = orderList[index];
        return _buildOrderCard(context, order, isLenderTab, orderProvider, themeColor);
      },
    );
  }

  Widget _buildOrderCard(
      BuildContext context,
      OrderModel order,
      bool isLender,
      OrderProvider orderProvider,
      Color themeColor,
      ) {
    Color statusColor;
    String statusText;

    switch (order.status) {
      case 'pending':
        statusColor = Colors.orange.shade700;
        statusText = 'Đợi duyệt';
        break;
      case 'approved':
        statusColor = Colors.green.shade700;
        statusText = 'Đã duyệt';
        break;
      case 'completed':
        statusColor = Colors.blue.shade700;
        statusText = 'Hoàn thành';
        break;
      case 'cancelled':
      default:
        statusColor = Colors.red.shade700;
        statusText = 'Đã hủy';
        break;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(order: order, isLenderTab: isLender),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ảnh xe máy nhỏ
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: order.motorbikeImageUrl.isNotEmpty
                        ? Image.network(
                      order.motorbikeImageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.motorcycle, color: Colors.grey),
                      ),
                    )
                        : Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey.shade100,
                      child: const Icon(Icons.motorcycle, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Thông tin chi tiết đơn hàng
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                order.motorbikeName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E1E1E)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withAlpha(26),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Thời gian: ${_formatDate(order.startDate)} - ${_formatDate(order.endDate)}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Thanh toán: ${order.paymentMethod}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tổng tiền:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            Text(
                              '${_formatPrice(order.totalPrice)}đ',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: themeColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Các nút hành động (nếu có)
            if (order.status == 'pending' || (isLender && order.status == 'approved')) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (!isLender && order.status == 'pending') ...[
                      // Nút hủy dành cho khách thuê
                      TextButton.icon(
                        onPressed: () => _updateStatus(context, orderProvider, order.id, 'cancelled', 'Đã hủy đơn thuê!'),
                        icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent, size: 18),
                        label: const Text('Hủy yêu cầu', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      ),
                    ],
                    if (isLender && order.status == 'pending') ...[
                      // Nút từ chối cho chủ xe
                      TextButton.icon(
                        onPressed: () => _updateStatus(context, orderProvider, order.id, 'cancelled', 'Đã từ chối đơn hàng!'),
                        icon: const Icon(Icons.close, color: Colors.redAccent, size: 18),
                        label: const Text('Từ chối', style: TextStyle(color: Colors.redAccent)),
                      ),
                      const SizedBox(width: 8),
                      // Nút chấp nhận cho chủ xe
                      ElevatedButton.icon(
                        onPressed: () => _updateStatus(context, orderProvider, order.id, 'approved', 'Đã phê duyệt đơn hàng!'),
                        icon: const Icon(Icons.check, size: 18, color: Colors.white),
                        label: const Text('Phê duyệt', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          minimumSize: Size.zero,
                        ),
                      ),
                    ],
                    if (isLender && order.status == 'approved') ...[
                      // Chủ xe bấm xác nhận hoàn thành khi khách trả xe
                      ElevatedButton.icon(
                        onPressed: () => _updateStatus(context, orderProvider, order.id, 'completed', 'Xác nhận trả xe thành công!'),
                        icon: const Icon(Icons.done_all, size: 18, color: Colors.white),
                        label: const Text('Xác nhận trả xe', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          minimumSize: Size.zero,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _updateStatus(
      BuildContext context,
      OrderProvider provider,
      String id,
      String status,
      String message,
      ) async {
    final success = await provider.updateOrderStatus(id, status);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: status == 'cancelled' ? Colors.redAccent : Colors.green),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật trạng thái thất bại!'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }
}