import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'add_contact_screen.dart';

class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  List<Map<String, dynamic>> _allContacts = [];
  List<Map<String, dynamic>> _filteredContacts = []; // List dùng để hiển thị khi search
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  // Load toàn bộ danh bạ từ SQLite
  Future<void> _loadContacts() async {
    setState(() => _isLoading = true);
    final contacts = await DBHelper().getContacts();
    setState(() {
      _allContacts = contacts;
      _filteredContacts = contacts; // Mặc định hiển thị tất cả
      _isLoading = false;
    });
  }

  // Hàm Lọc (Search)
  void _filterContacts(String query) {
    if (query.isEmpty) {
      setState(() => _filteredContacts = _allContacts);
    } else {
      setState(() {
        _filteredContacts = _allContacts.where((contact) {
          final name = contact['name']?.toString().toLowerCase() ?? '';
          final phone = contact['phone']?.toString().toLowerCase() ?? '';
          final searchLower = query.toLowerCase();
          return name.contains(searchLower) || phone.contains(searchLower);
        }).toList();
      });
    }
  }

  // Hàm Xoá
  Future<void> _deleteContact(int id) async {
    await DBHelper().deleteContact(id);
    _loadContacts(); // Tải lại danh sách sau khi xoá
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xoá danh bạ!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('My Contacts', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddContactScreen()),
              );
              _loadContacts();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // THANH SEARCH Y HỆT MOCKUP
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterContacts,
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),

          // DANH SÁCH
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredContacts.isEmpty
                ? const Center(child: Text('Không tìm thấy danh bạ.'))
                : ListView.separated(
              itemCount: _filteredContacts.length,
              separatorBuilder: (context, index) => const Divider(indent: 70, height: 1),
              itemBuilder: (context, index) {
                final contact = _filteredContacts[index];
                return ListTile(
                  leading: contact['avatar'] != null
                      ? CircleAvatar(backgroundImage: MemoryImage(contact['avatar']), radius: 22)
                      : const CircleAvatar(backgroundColor: Colors.orange, radius: 22, child: Icon(Icons.person, color: Colors.white)),
                  title: Text(contact['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(contact['phone'] ?? '', style: const TextStyle(color: Colors.grey)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _deleteContact(contact['id']),
                  ),
                  onTap: () async {
                    // BẤM VÀO ĐỂ SỬA
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddContactScreen(contact: contact),
                      ),
                    );
                    _loadContacts();
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}