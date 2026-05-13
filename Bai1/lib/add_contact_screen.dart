import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'db_helper.dart';

class AddContactScreen extends StatefulWidget {
  final Map<String, dynamic>? contact; // Nhận dữ liệu nếu đang ở chế độ Sửa

  const AddContactScreen({super.key, this.contact});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  File? _avatarFile;
  Uint8List? _existingAvatarBytes; // Chứa ảnh cũ nếu đang sửa

  @override
  void initState() {
    super.initState();
    // Nếu có dữ liệu truyền vào (Chế độ Sửa), điền sẵn vào các ô
    if (widget.contact != null) {
      _nameController.text = widget.contact!['name'] ?? '';
      _phoneController.text = widget.contact!['phone'] ?? '';
      _emailController.text = widget.contact!['email'] ?? '';
      _existingAvatarBytes = widget.contact!['avatar'];
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _avatarFile = File(pickedFile.path);
        _existingAvatarBytes = null; // Bỏ ảnh cũ nếu chọn ảnh mới
      });
    }
  }

  Future<void> _saveContact() async {
    if (_nameController.text.isEmpty || _phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tên và số điện thoại không được để trống!')),
      );
      return;
    }

    // Xử lý lưu ảnh: Dùng ảnh mới nếu có, không thì giữ ảnh cũ
    Uint8List? avatarToSave = _existingAvatarBytes;
    if (_avatarFile != null) {
      avatarToSave = await _avatarFile!.readAsBytes();
    }

    final contactData = {
      'name': _nameController.text,
      'phone': _phoneController.text,
      'email': _emailController.text,
      'avatar': avatarToSave,
    };

    if (widget.contact == null) {
      // CHẾ ĐỘ THÊM
      await DBHelper().insertContact(contactData);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm danh bạ!')));
    } else {
      // CHẾ ĐỘ SỬA
      await DBHelper().updateContact(widget.contact!['id'], contactData);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật danh bạ!')));
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.contact != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Sửa danh bạ' : 'Thêm danh bạ')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onTap: () => _pickImage(ImageSource.gallery),
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: _avatarFile != null
                      ? FileImage(_avatarFile!)
                      : (_existingAvatarBytes != null ? MemoryImage(_existingAvatarBytes!) as ImageProvider : null),
                  child: (_avatarFile == null && _existingAvatarBytes == null)
                      ? const Icon(Icons.camera_alt, size: 50, color: Colors.grey) : null,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên'),
              ),
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Số điện thoại'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveContact,
                child: Text(isEditing ? 'Cập nhật' : 'Lưu vào DB'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}