import 'package:flutter/material.dart';
import 'package:flutter_localdb/model/note_model.dart';
import 'package:flutter_localdb/services/database_helper.dart';

class TagManagerScreen extends StatefulWidget {
  const TagManagerScreen({super.key});

  @override
  State<TagManagerScreen> createState() => _TagManagerScreenState();
}

class _TagManagerScreenState extends State<TagManagerScreen> {
  List<Tag> _tags = [];

  static const List<int> _colorOptions = [
    0xFFFF6B9D, 0xFF6ECFFF, 0xFF5CE0A0, 0xFFFFD166,
    0xFFB06EFF, 0xFFFF8C5A, 0xFF00C9A7, 0xFFFF6B6B,
  ];

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    final tags = await DatabaseHelper.instance.getAllTags();
    if (mounted) setState(() => _tags = tags);
  }

  Future<void> _deleteTag(Tag tag) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(children: [
          Text('🗑️ ', style: TextStyle(fontSize: 22)),
          Text('ลบป้ายกำกับ',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
        ]),
        content:
            Text('ลบ "${tag.name}" ออกจากทุกบันทึกด้วยใช่ไหม?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF5A5A)),
            child: const Text('ลบเลย'),
          ),
        ],
      ),
    );
    if (confirm == true && tag.id != null) {
      await DatabaseHelper.instance.deleteTag(tag.id!);
      _loadTags();
    }
  }

  Future<void> _createTag() async {
    final nameCtrl = TextEditingController();
    int selectedColor = _colorOptions[0];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(children: [
            Text('🏷️ ', style: TextStyle(fontSize: 22)),
            Text('สร้างป้ายกำกับใหม่',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
          ]),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'ชื่อป้ายกำกับ',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              const Text('เลือกสี 🎨',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _colorOptions
                    .map((color) => GestureDetector(
                          onTap: () => setDialogState(
                              () => selectedColor = color),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(color),
                              shape: BoxShape.circle,
                              border: selectedColor == color
                                  ? Border.all(
                                      color: Colors.white, width: 3)
                                  : null,
                              boxShadow: selectedColor == color
                                  ? [
                                      BoxShadow(
                                          color: Color(color)
                                              .withValues(alpha: 0.5),
                                          blurRadius: 8)
                                    ]
                                  : null,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('ยกเลิก')),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                await DatabaseHelper.instance
                    .insertTag(Tag(name: name, color: selectedColor));
                if (ctx.mounted) Navigator.pop(ctx);
                _loadTags();
              },
              child: const Text('สร้าง ✨'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(
          children: [
            Text('🏷️ ', style: TextStyle(fontSize: 22)),
            Text('จัดการป้ายกำกับ',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
          ],
        ),
      ),
      body: _tags.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('🏷️', style: TextStyle(fontSize: 64)),
                  SizedBox(height: 16),
                  Text(
                    'ยังไม่มีป้ายกำกับ\nกด + เพื่อสร้างเลย!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Color(0xFFBBAFB8),
                        fontSize: 16,
                        height: 1.6),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _tags.length,
              itemBuilder: (context, index) {
                final tag = _tags[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(tag.color).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Color(tag.color).withValues(alpha: 0.3),
                          width: 1.5),
                    ),
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Color(tag.color),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('🏷️',
                              style: TextStyle(fontSize: 18)),
                        ),
                      ),
                      title: Text(
                        tag.name,
                        style: TextStyle(
                          color: Color(tag.color),
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Text('🗑️',
                            style: TextStyle(fontSize: 20)),
                        onPressed: () => _deleteTag(tag),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createTag,
        icon: const Icon(Icons.add),
        label: const Text('สร้างป้ายกำกับ',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}