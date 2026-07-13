import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motorbike_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/motorbike_provider.dart';

class AddMotorbikeScreen extends StatefulWidget {
  const AddMotorbikeScreen({super.key});

  @override
  State<AddMotorbikeScreen> createState() => _AddMotorbikeScreenState();
}

class _AddMotorbikeScreenState extends State<AddMotorbikeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customUrlController = TextEditingController();

  String _selectedCategory = 'Xe ga';
  final List<String> _categories = ['Xe ga', 'Xe số', 'Xe côn'];
  
  // Danh sách ảnh mẫu chất lượng cao tương ứng với từng loại xe
  final Map<String, String> _presetImages = {
    'Xe ga (Vision)': 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=500&q=80',
    'Xe côn (Exciter)': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?auto=format&fit=crop&w=500&q=80',
    'Xe số (Wave)': 'https://images.unsplash.com/photo-1599819811279-d5ad9cccf838?auto=format&fit=crop&w=500&q=80',
    'Vespa': 'https://images.unsplash.com/photo-1449426468159-d96dbf08f19f?auto=format&fit=crop&w=500&q=80',
  };

  late String _selectedImageUrl;
  bool _useCustomUrl = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Đặt mặc định ảnh đầu tiên
    _selectedImageUrl = _presetImages.values.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _customUrlController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final motorbikeProvider = Provider.of<MotorbikeProvider>(context, listen: false);

    if (authProvider.currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lỗi: Bạn cần đăng nhập để đăng xe!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final String finalImageUrl = _useCustomUrl ? _customUrlController.text.trim() : _selectedImageUrl;

    final newBike = MotorbikeModel(
      id: '', // Sẽ được sinh tự động trên Firestore trong addMotorbike()
      ownerId: authProvider.currentUser!.uid,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      pricePerDay: double.parse(_priceController.text.trim()),
      location: _locationController.text.trim(),
      imageUrls: [finalImageUrl.isNotEmpty ? finalImageUrl : _presetImages.values.first],
      isAvailable: true,
      category: _selectedCategory,
      rating: 5.0,
    );

    final success = await motorbikeProvider.addMotorbike(newBike);

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đăng ký xe cho thuê mới thành công!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Quay lại trang cá nhân
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Có lỗi xảy ra khi lưu xe. Vui lòng thử lại!'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color(0xFF0F4C81);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Đăng Ký Xe Cho Thuê',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: themeColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Mô tả ngắn
              Text(
                'Nhập thông tin chi tiết xe máy của bạn để bắt đầu cho thuê và tăng thu nhập.',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.4),
              ),
              const SizedBox(height: 24),

              // 1. Tên xe máy
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Tên xe máy',
                  hintText: 'Ví dụ: Honda Air Blade 2023, Yamaha Exciter 150',
                  prefixIcon: Icon(Icons.motorcycle, color: themeColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập tên xe máy';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // 2. Danh mục loại xe
              const Text(
                'Phân loại xe',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              Row(
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12.0),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        }
                      },
                      backgroundColor: Colors.white,
                      selectedColor: themeColor,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade700,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: isSelected ? Colors.transparent : Colors.grey.shade300),
                      ),
                      showCheckmark: false,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // 3. Giá thuê mỗi ngày
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Giá thuê / ngày (VNĐ)',
                  hintText: 'Ví dụ: 150000',
                  prefixIcon: Icon(Icons.monetization_on_outlined, color: themeColor),
                  suffixText: 'đ/ngày',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập giá thuê';
                  }
                  final price = double.tryParse(value);
                  if (price == null || price <= 0) {
                    return 'Giá thuê phải là một số hợp lệ lớn hơn 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // 4. Địa điểm nhận xe
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: 'Địa điểm giao nhận xe',
                  hintText: 'Ví dụ: Quận 1, TP. Hồ Chí Minh',
                  prefixIcon: Icon(Icons.location_on_outlined, color: themeColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập địa điểm giao nhận xe';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // 5. Mô tả chi tiết
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Mô tả chi tiết',
                  hintText: 'Nhập thông tin chi tiết về tình trạng xe, phụ kiện đi kèm (mũ bảo hiểm, áo mưa), giấy tờ xe cần thiết...',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(bottom: 40.0),
                    child: Icon(Icons.description_outlined, color: themeColor),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Vui lòng nhập mô tả xe';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 18),

              // 6. Ảnh xe máy (Chọn ảnh mẫu hoặc nhập URL)
              const Text(
                'Hình ảnh xe máy',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 12),
              
              // Chọn nguồn ảnh bằng ChoiceChip hiện đại
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Ảnh mẫu nhanh'),
                    selected: !_useCustomUrl,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _useCustomUrl = false;
                        });
                      }
                    },
                    backgroundColor: Colors.white,
                    selectedColor: themeColor,
                    labelStyle: TextStyle(
                      color: !_useCustomUrl ? Colors.white : Colors.grey.shade700,
                      fontWeight: !_useCustomUrl ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: !_useCustomUrl ? Colors.transparent : Colors.grey.shade300),
                    ),
                    showCheckmark: false,
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('URL tự nhập'),
                    selected: _useCustomUrl,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _useCustomUrl = true;
                        });
                      }
                    },
                    backgroundColor: Colors.white,
                    selectedColor: themeColor,
                    labelStyle: TextStyle(
                      color: _useCustomUrl ? Colors.white : Colors.grey.shade700,
                      fontWeight: _useCustomUrl ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: _useCustomUrl ? Colors.transparent : Colors.grey.shade300),
                    ),
                    showCheckmark: false,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (!_useCustomUrl) ...[
                // Hiển thị lưới các ảnh Preset để chọn
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _presetImages.entries.map((entry) {
                      final isSelected = _selectedImageUrl == entry.value;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedImageUrl = entry.value;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? themeColor : Colors.grey.shade300,
                              width: isSelected ? 3 : 1.5,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              children: [
                                Image.network(
                                  entry.value,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, err, stack) => Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey.shade100,
                                    child: const Icon(Icons.image, color: Colors.grey),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    color: Colors.black.withAlpha(150),
                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                    child: Text(
                                      entry.key,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(color: Colors.white, fontSize: 10),
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: Container(
                                      decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                                      padding: const EdgeInsets.all(2),
                                      child: const Icon(Icons.check, color: Colors.white, size: 12),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ] else ...[
                // TextFormField nhập URL tùy chỉnh
                TextFormField(
                  controller: _customUrlController,
                  decoration: InputDecoration(
                    labelText: 'Địa chỉ ảnh URL (định dạng http/https)',
                    prefixIcon: Icon(Icons.link_outlined, color: themeColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) {
                    if (_useCustomUrl && (value == null || value.trim().isEmpty)) {
                      return 'Vui lòng nhập địa chỉ ảnh URL';
                    }
                    if (_useCustomUrl && !value!.trim().startsWith('http')) {
                      return 'Đường dẫn ảnh phải bắt đầu bằng http hoặc https';
                    }
                    return null;
                  },
                ),
              ],
              
              const SizedBox(height: 36),

              // Nút Submit
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text(
                        'ĐĂNG KÝ CHO THUÊ XE',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5),
                      ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
