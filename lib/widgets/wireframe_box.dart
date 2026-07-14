import 'package:flutter/material.dart';

/// Widget khung placeholder dùng khi đang tải dữ liệu (skeleton loading).
/// Hiển thị 1 khối chữ nhật xám với hiệu ứng nhấp nháy nhẹ.
class WireframeBox extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const WireframeBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius,
  });

  @override
  State<WireframeBox> createState() => _WireframeBoxState();
}

class _WireframeBoxState extends State<WireframeBox> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Colors.grey.withAlpha((_animation.value * 60).toInt()),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(12),
          ),
        );
      },
    );
  }
}

/// Khung skeleton mô phỏng đúng layout của 1 MotorbikeCard,
/// dùng khi MotorbikeProvider đang isLoading trên HomeScreen/SavedScreen.
class MotorbikeCardSkeleton extends StatelessWidget {
  const MotorbikeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(20),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.3,
            child: WireframeBox(
              height: double.infinity,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const WireframeBox(height: 12, width: 100),
                const SizedBox(height: 8),
                const WireframeBox(height: 10, width: 70),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    WireframeBox(height: 12, width: 60),
                    WireframeBox(height: 12, width: 30),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grid skeleton hiển thị nhiều MotorbikeCardSkeleton cùng lúc,
/// dùng để thay thế CircularProgressIndicator trong HomeScreen/SavedScreen.
class MotorbikeGridSkeleton extends StatelessWidget {
  final int itemCount;

  const MotorbikeGridSkeleton({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.76,
      ),
      itemBuilder: (context, index) => const MotorbikeCardSkeleton(),
    );
  }
}