import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'models/note.dart';
import 'database/database_helper.dart';

void main() {
  runApp(const MyNotesApp());
}

class MyNotesApp extends StatelessWidget {
  const MyNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ghi chú cá nhân',
      theme: ThemeData(
        primarySwatch: Colors.amber,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.amber,
          foregroundColor: Colors.black87,
          elevation: 1,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// Danh sách các mã màu Pastel siêu đẹp dùng chung cho cả app
const List<int> noteColors = [
  0xFFFFFFFF, // Trắng (Mặc định)
  0xFFFFF59D, // Vàng nhạt
  0xFFA5D6A7, // Xanh lá
  0xFF90CAF9, // Xanh dương
  0xFFF48FB1, // Hồng
  0xFFCE93D8, // Tím
];

// ==========================================
// MÀN HÌNH CHÍNH: DANH SÁCH & LỌC GHI CHÚ
// ==========================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> _notes = [];
  bool _isLoading = true;
  int? _selectedFilterColor; // Biến lưu màu đang được chọn để lọc (null = xem tất cả)

  @override
  void initState() {
    super.initState();
    _refreshNotes();
  }

  Future<void> _refreshNotes() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getAllNotes();
    setState(() {
      _notes = data;
      _isLoading = false;
    });
  }

  Future<bool?> _confirmDelete(BuildContext context, Note note) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa ghi chú "${note.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await DatabaseHelper.instance.delete(note.id!);
              if (context.mounted) Navigator.pop(context, true);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // KỸ THUẬT LỌC: Lấy ra danh sách ghi chú thỏa mãn điều kiện màu sắc
    final displayedNotes = _selectedFilterColor == null 
        ? _notes 
        : _notes.where((n) => n.color == _selectedFilterColor).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ghi chú của tôi', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // THANH LỌC MÀU SẮC (Nằm ngang trên cùng)
          Container(
            height: 60,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              // Thêm 1 ô "Tất cả" (null) vào đầu danh sách màu
              itemCount: noteColors.length + 1, 
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Ô "Xóa bộ lọc" (Xem tất cả)
                  return GestureDetector(
                    onTap: () => setState(() => _selectedFilterColor = null),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        color: _selectedFilterColor == null ? Colors.amber : Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade300)
                      ),
                      alignment: Alignment.center,
                      child: Text("Tất cả", style: TextStyle(fontWeight: _selectedFilterColor == null ? FontWeight.bold : FontWeight.normal)),
                    ),
                  );
                }
                
                final colorVal = noteColors[index - 1];
                final isSelected = _selectedFilterColor == colorVal;
                
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilterColor = colorVal),
                  child: Container(
                    width: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Color(colorVal),
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? Colors.amber : Colors.grey.shade300, width: isSelected ? 3 : 1),
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.black54) : null,
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),

          // DANH SÁCH GHI CHÚ
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : displayedNotes.isEmpty
                    ? const Center(child: Text("Không có ghi chú nào phù hợp!", style: TextStyle(fontSize: 16, color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: displayedNotes.length,
                        itemBuilder: (context, index) {
                          final note = displayedNotes[index];
                          return Dismissible(
                            key: Key(note.id.toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: Colors.red,
                              child: const Icon(Icons.delete, color: Colors.white, size: 30),
                            ),
                            confirmDismiss: (direction) => _confirmDelete(context, note),
                            onDismissed: (direction) {
                              _refreshNotes();
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xóa ghi chú')));
                            },
                            child: Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 12),
                              // ĐỔ MÀU NỀN CHO THẺ CARD
                              color: Color(note.color), 
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 8),
                                    Text(note.content, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[800])),
                                    const SizedBox(height: 8),
                                    Text(note.createdAt, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                  ],
                                ),
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(builder: (context) => AddEditNoteScreen(note: note)));
                                  _refreshNotes(); 
                                },
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEditNoteScreen()));
          _refreshNotes(); 
        },
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }
}

// ==========================================
// MÀN HÌNH THÊM / CHỈNH SỬA & CHỌN MÀU
// ==========================================
class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  int _selectedColor = 0xFFFFFFFF; // Màu mặc định khi tạo mới là Trắng

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _selectedColor = widget.note!.color; // Lấy màu cũ đổ vào giao diện
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tiêu đề không được để trống!'), backgroundColor: Colors.red));
      return;
    }

    final now = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());

    if (widget.note == null) {
      final newNote = Note(title: title, content: content, createdAt: now, color: _selectedColor);
      await DatabaseHelper.instance.insert(newNote);
    } else {
      final updatedNote = Note(
        id: widget.note!.id,
        title: title,
        content: content,
        createdAt: now,
        color: _selectedColor, // Lưu lại màu mới
      );
      await DatabaseHelper.instance.update(updatedNote);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Đổi nền toàn bộ màn hình sửa theo màu đang chọn
      backgroundColor: Color(_selectedColor), 
      appBar: AppBar(
        title: Text(widget.note == null ? 'Thêm Ghi chú' : 'Sửa Ghi chú'),
        backgroundColor: Colors.transparent, // Làm trong suốt AppBar để lộ màu nền
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.check, size: 30),
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Column(
        children: [
          // BẢNG CHỌN MÀU
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: noteColors.map((colorVal) {
                final isSelected = _selectedColor == colorVal;
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = colorVal),
                  child: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: Color(colorVal),
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? Colors.black87 : Colors.grey.shade400, width: isSelected ? 3 : 1),
                      boxShadow: [
                        if (isSelected) BoxShadow(color: Colors.black26, blurRadius: 4, offset: const Offset(0, 2))
                      ]
                    ),
                    child: isSelected ? const Icon(Icons.check, color: Colors.black87) : null,
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(),

          // KHU VỰC NHẬP TEXT
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _titleController,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(hintText: 'Tiêu đề', border: InputBorder.none),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _contentController,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      style: const TextStyle(fontSize: 18),
                      decoration: const InputDecoration(hintText: 'Nhập nội dung ghi chú ở đây...', border: InputBorder.none),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}