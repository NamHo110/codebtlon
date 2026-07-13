import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/motorbike_provider.dart';
import '../../widgets/motorbike_card.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final motorbikeProvider = Provider.of<MotorbikeProvider>(context);
    final themeColor = const Color(0xFF0F4C81);

    // Lấy danh sách ID xe đã lưu của người dùng
    final savedIds = authProvider.currentUser?.savedMotorbikeIds ?? [];

    // Lọc danh sách xe máy tương ứng từ MotorbikeProvider
    final savedBikes = motorbikeProvider.motorbikes.where((bike) => savedIds.contains(bike.id)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text(
          'Xe Đã Lưu',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: themeColor,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => motorbikeProvider.fetchMotorbikes(), // Hỗ trợ kéo thả để tải lại danh sách
        color: themeColor,
        child: savedBikes.isEmpty
            ? SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(), // Đảm bảo luôn cuộn được để RefreshIndicator hoạt động
                child: Container(
                  height: MediaQuery.of(context).size.height - kToolbarHeight - kBottomNavigationBarHeight - 100,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Icon trái tim trống mờ ảo với hiệu ứng vòng tròn
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: themeColor.withAlpha(15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.favorite_border_rounded,
                          color: themeColor.withAlpha(150),
                          size: 72,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Danh sách trống',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Bạn chưa lưu chiếc xe nào. Hãy nhấn thả tim những chiếc xe yêu thích tại Trang chủ để lưu lại nhé!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: savedBikes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.76, // Đảm bảo khớp tỷ lệ với trang chủ
                ),
                itemBuilder: (context, index) {
                  return MotorbikeCard(bike: savedBikes[index]);
                },
              ),
      ),
    );
  }
}
