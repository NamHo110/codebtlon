import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motorbike_model.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class MotorbikeDetailScreen extends StatefulWidget {
  final MotorbikeModel bike;

  const MotorbikeDetailScreen({super.key, required this.bike});

  @override
  State<MotorbikeDetailScreen> createState() => _MotorbikeDetailScreenState();
}

class _MotorbikeDetailScreenState extends State<MotorbikeDetailScreen> {
  static const Color _themeColor = Color(0xFF0F4C81);

  late DateTime _startDate;
  late DateTime _endDate;
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now().add(const Duration(days: 1));
    _endDate = DateTime.now().add(const Duration(days: 2));
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  int get _calculatedDays {
    final days = _endDate.difference(_startDate).inDays;
    return days <= 0 ? 1 : days;
  }

  double get _totalPrice => widget.bike.pricePerDay * _calculatedDays;

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  Future<void> _confirmBooking() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập để thực hiện đặt thuê xe!'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    final newOrder = OrderModel(
      id: '',
      renterId: authProvider.currentUser!.uid,
      lenderId: widget.bike.ownerId,
      motorbikeId: widget.bike.id,
      motorbikeName: widget.bike.name,
      motorbikeImageUrl: widget.bike.imageUrls.isNotEmpty ? widget.bike.imageUrls[0] : '',
      pricePerDay: widget.bike.pricePerDay,
      startDate: _startDate,
      endDate: _endDate,
      totalPrice: _totalPrice,
      status: 'pending',
      paymentMethod: 'Tiền mặt',
      createdAt: DateTime.now(),
    );

    final success = await orderProvider.createOrder(newOrder);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gửi yêu cầu đặt thuê xe thành công!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đặt xe thất bại. Vui lòng thử lại!'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final bike = widget.bike;
    final isSaved = authProvider.currentUser?.savedMotorbikeIds.contains(bike.id) ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: CustomScrollView(
        slivers: [
          // Ảnh lớn + AppBar nổi
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: _themeColor,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.black.withAlpha(80),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black.withAlpha(80),
                  child: IconButton(
                    icon: Icon(
                      isSaved ? Icons.favorite : Icons.favorite_border,
                      color: isSaved ? Colors.redAccent : Colors.white,
                    ),
                    onPressed: () {
                      authProvider.toggleSaveMotorbike(bike.id);
                    },
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: bike.imageUrls.isNotEmpty
                  ? PageView.builder(
                itemCount: bike.imageUrls.length,
                onPageChanged: (index) {
                  setState(() => _currentImageIndex = index);
                },
                itemBuilder: (context, index) {
                  return Image.network(
                    bike.imageUrls[index],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.motorcycle, size: 60, color: Colors.grey),
                    ),
                  );
                },
              )
                  : Container(
                color: Colors.grey.shade200,
                child: const Icon(Icons.motorcycle, size: 60, color: Colors.grey),
              ),
            ),
          ),

          // Chấm chỉ số ảnh (nếu có nhiều ảnh)
          if (bike.imageUrls.length > 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(bike.imageUrls.length, (index) {
                    final isActive = index == _currentImageIndex;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: isActive ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isActive ? _themeColor : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            ),

          // Nội dung chi tiết
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tên & Rating
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          bike.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF1E1E1E)),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 20),
                          const SizedBox(width: 4),
                          Text(bike.rating.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category & Địa điểm
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _themeColor.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          bike.category,
                          style: const TextStyle(color: _themeColor, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          bike.location,
                          style: const TextStyle(color: Colors.grey, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!bike.isAvailable)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                          child: Text('Hết xe', style: TextStyle(color: Colors.red.shade700, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Giá thuê
                  Text(
                    '${_formatPrice(bike.pricePerDay)}đ / ngày',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: _themeColor),
                  ),
                  const SizedBox(height: 16),

                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  // Mô tả
                  const Text('Mô tả xe', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E1E1E))),
                  const SizedBox(height: 6),
                  Text(
                    bike.description,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5, height: 1.5),
                  ),
                  const SizedBox(height: 20),

                  const Divider(height: 1),
                  const SizedBox(height: 16),

                  // Chọn thời gian thuê
                  const Text('Chọn thời gian thuê', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E1E1E))),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickStartDate,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Ngày bắt đầu', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                                const SizedBox(height: 4),
                                Text(_formatDate(_startDate), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: _pickEndDate,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Ngày kết thúc', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                                const SizedBox(height: 4),
                                Text(_formatDate(_endDate), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Phương thức thanh toán
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.payments_outlined, color: Colors.green.shade600),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Phương thức thanh toán', style: TextStyle(fontSize: 11, color: Colors.grey)),
                            const SizedBox(height: 2),
                            Text('Tiền mặt (Thanh toán khi nhận xe)',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green.shade700)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Khoảng trống để không bị đè bởi bottom bar
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      // Thanh tính tiền & nút xác nhận cố định dưới cùng
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10, offset: const Offset(0, -4))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Tổng cộng ($_calculatedDays ngày)', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatPrice(_totalPrice)}đ',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: _themeColor),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: bike.isAvailable ? _confirmBooking : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _themeColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  bike.isAvailable ? 'Xác nhận đặt' : 'Xe không khả dụng',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}