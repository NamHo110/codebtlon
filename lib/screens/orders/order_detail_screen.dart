import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;
  final bool isLenderTab;

  const OrderDetailScreen({
    super.key,
    required this.order,
    required this.isLenderTab,
  });

  static const Color _themeColor = Color(0xFF0F4C81);

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  int get _rentalDays {
    final days = order.endDate.difference(order.startDate).inDays;
    return days <= 0 ? 1 : days;
  }

  ({Color color, String text}) _statusInfo(String status) {
    switch (status) {
      case 'pending':
        return (color: Colors.orange.shade700, text: 'Đợi duyệt');
      case 'approved':
        return (color: Colors.green.shade700, text: 'Đã duyệt');
      case 'completed':
        return (color: Colors.blue.shade700, text: 'Hoàn thành');
      case 'cancelled':
      default:
        return (color: Colors.red.shade700, text: 'Đã hủy');
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _statusInfo(order.status);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text('Chi tiết đơn thuê', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: _themeColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Trạng thái đơn hàng nổi bật
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: status.color.withAlpha(26),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: status.color.withAlpha(60)),
              ),
              child: Column(
                children: [
                  Icon(
                    order.status == 'completed'
                        ? Icons.done_all
                        : order.status == 'cancelled'
                        ? Icons.cancel_outlined
                        : order.status == 'approved'
                        ? Icons.check_circle_outline
                        : Icons.hourglass_top_outlined,
                    color: status.color,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(status.text, style: TextStyle(color: status.color, fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Thông tin xe
            _sectionCard(
              title: 'Thông tin xe',
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: order.motorbikeImageUrl.isNotEmpty
                        ? Image.network(
                      order.motorbikeImageUrl,
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 90,
                        height: 90,
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.motorcycle, color: Colors.grey),
                      ),
                    )
                        : Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey.shade100,
                      child: const Icon(Icons.motorcycle, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.motorbikeName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E1E1E))),
                        const SizedBox(height: 6),
                        Text('${_formatPrice(order.pricePerDay)}đ / ngày',
                            style: const TextStyle(color: _themeColor, fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Thời gian thuê
            _sectionCard(
              title: 'Thời gian thuê',
              child: Column(
                children: [
                  _infoRow('Ngày bắt đầu', _formatDate(order.startDate)),
                  const Divider(height: 20),
                  _infoRow('Ngày kết thúc', _formatDate(order.endDate)),
                  const Divider(height: 20),
                  _infoRow('Tổng số ngày thuê', '$_rentalDays ngày'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Thanh toán
            _sectionCard(
              title: 'Thanh toán',
              child: Column(
                children: [
                  _infoRow('Phương thức', order.paymentMethod),
                  const Divider(height: 20),
                  _infoRow('Đơn giá', '${_formatPrice(order.pricePerDay)}đ / ngày'),
                  const Divider(height: 20),
                  _infoRow(
                    'Tổng cộng',
                    '${_formatPrice(order.totalPrice)}đ',
                    valueStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _themeColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Thông tin đơn hàng
            _sectionCard(
              title: 'Thông tin đơn hàng',
              child: Column(
                children: [
                  _infoRow('Mã đơn hàng', '#${order.id.length > 8 ? order.id.substring(0, 8) : order.id}'),
                  const Divider(height: 20),
                  _infoRow('Ngày tạo đơn',
                      '${_formatDate(order.createdAt)} lúc ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Nút hành động theo trạng thái và vai trò
            _buildActionButtons(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E1E1E))),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {TextStyle? valueStyle}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        Text(value, style: valueStyle ?? const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E1E1E))),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final buttons = <Widget>[];

    if (!isLenderTab && order.status == 'pending') {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _updateStatus(context, 'cancelled', 'Đã hủy đơn thuê!'),
            icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent),
            label: const Text('Hủy yêu cầu', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.redAccent),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      );
    }

    if (isLenderTab && order.status == 'pending') {
      buttons.add(
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _updateStatus(context, 'cancelled', 'Đã từ chối đơn hàng!'),
                icon: const Icon(Icons.close, color: Colors.redAccent),
                label: const Text('Từ chối', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _updateStatus(context, 'approved', 'Đã phê duyệt đơn hàng!'),
                icon: const Icon(Icons.check, color: Colors.white),
                label: const Text('Phê duyệt', style: TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (isLenderTab && order.status == 'approved') {
      buttons.add(
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _updateStatus(context, 'completed', 'Xác nhận trả xe thành công!'),
            icon: const Icon(Icons.done_all, color: Colors.white),
            label: const Text('Xác nhận trả xe', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _themeColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      );
    }

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Column(children: buttons);
  }

  void _updateStatus(BuildContext context, String status, String message) async {
    final provider = Provider.of<OrderProvider>(context, listen: false);
    final success = await provider.updateOrderStatus(order.id, status);
    if (context.mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: status == 'cancelled' ? Colors.redAccent : Colors.green),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật trạng thái thất bại!'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }
}