import 'package:flutter/material.dart';
import 'package:flutter_localdb/model/note_model.dart';
import 'package:flutter_localdb/services/database_helper.dart';
import 'package:intl/intl.dart';

class NoteFormScreen extends StatefulWidget {
  final Note? note;
  const NoteFormScreen({super.key, this.note});

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;
  DateTime? _deadline;
  List<Tag> _allTags = [];
  List<Tag> _selectedTags = [];
  bool _isSaving = false;

  bool get _isEditing => widget.note != null;

  static const List<int> _tagColorOptions = [
    0xFFFF6B9D, 0xFF6ECFFF, 0xFF5CE0A0, 0xFFFFD166,
    0xFFB06EFF, 0xFFFF8C5A, 0xFF00C9A7, 0xFFFF6B6B,
  ];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note?.title ?? '');
    _contentCtrl = TextEditingController(text: widget.note?.content ?? '');
    _deadline = widget.note?.deadline;
    _selectedTags = List.from(widget.note?.tags ?? []);
    _loadTags();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTags() async {
    final tags = await DatabaseHelper.instance.getAllTags();
    if (mounted) setState(() => _allTags = tags);
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFFFF6B9D)),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline ?? now),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFFFF6B9D)),
        ),
        child: child!,
      ),
    );
    if (time == null) return;
    setState(() {
      _deadline =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final note = Note(
      id: widget.note?.id,
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      deadline: _deadline,
      tags: _selectedTags,
    );
    if (_isEditing) {
      await DatabaseHelper.instance.updateNote(note);
    } else {
      await DatabaseHelper.instance.insertNote(note);
    }
    if (mounted) Navigator.pop(context);
  }

  void _toggleTag(Tag tag) {
    setState(() {
      if (_selectedTags.any((t) => t.id == tag.id)) {
        _selectedTags.removeWhere((t) => t.id == tag.id);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  Future<void> _createNewTag() async {
    final nameCtrl = TextEditingController();
    int selectedColor = _tagColorOptions[0];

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
                decoration: InputDecoration(
                  labelText: 'ชื่อป้ายกำกับ',
                  prefixIcon: const Text('✍️',
                      style: TextStyle(fontSize: 18)),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 44),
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
                children: _tagColorOptions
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
                                        blurRadius: 8,
                                      )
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
                final id = await DatabaseHelper.instance
                    .insertTag(Tag(name: name, color: selectedColor));
                final newTag =
                    Tag(id: id, name: name, color: selectedColor);
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  setState(() {
                    _allTags.add(newTag);
                    _selectedTags.add(newTag);
                  });
                }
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
    final fmt = DateFormat('d MMM yyyy, HH:mm', 'th');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Text(_isEditing ? '✏️' : '📝',
                style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(_isEditing ? 'แก้ไขบันทึก' : 'บันทึกใหม่',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 20)),
          ],
        ),
        actions: [
          _isSaving
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFFF6B9D))),
                )
              : Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilledButton(
                    onPressed: _save,
                    child: const Text('บันทึก 💾',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title field
            _sectionLabel('📌 หัวข้อ'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                hintText: 'ใส่หัวข้อบันทึก...',
                hintStyle: TextStyle(color: Color(0xFFCCAFBB)),
              ),
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 16),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'กรุณาใส่หัวข้อ' : null,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            // Content field
            _sectionLabel('📝 รายละเอียด'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _contentCtrl,
              decoration: const InputDecoration(
                hintText: 'เขียนอะไรก็ได้...',
                hintStyle: TextStyle(color: Color(0xFFCCAFBB)),
                alignLabelWithHint: true,
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 16),

            // Deadline picker
            _sectionLabel('⏰ วันกำหนดส่ง'),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDeadline,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _deadline != null
                      ? const Color(0xFFEEFFF5)
                      : const Color(0xFFFFF0F7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _deadline != null
                        ? const Color(0xFF5CE0A0)
                        : const Color(0xFFFFD6E7),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(_deadline != null ? '✅' : '📅',
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _deadline != null
                            ? fmt.format(_deadline!)
                            : 'เพิ่มวันกำหนดส่ง (ไม่บังคับ)',
                        style: TextStyle(
                          color: _deadline != null
                              ? const Color(0xFF2ECC71)
                              : const Color(0xFFBBAFB8),
                          fontWeight: _deadline != null
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (_deadline != null)
                      GestureDetector(
                        onTap: () => setState(() => _deadline = null),
                        child: const Icon(Icons.close,
                            size: 18, color: Color(0xFF888888)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tags section
            Row(
              children: [
                _sectionLabel('🏷️ ป้ายกำกับ'),
                const Spacer(),
                GestureDetector(
                  onTap: _createNewTag,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD6E7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, size: 16, color: Color(0xFFFF6B9D)),
                        SizedBox(width: 4),
                        Text('สร้างใหม่',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFFFF6B9D),
                              fontWeight: FontWeight.w700,
                            )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _allTags.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8FC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFFFFD6E7), width: 1.5),
                    ),
                    child: const Center(
                      child: Text(
                        'ยังไม่มีป้ายกำกับ\nกด "สร้างใหม่" เพื่อเพิ่ม 🌸',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Color(0xFFCCAFBB), fontSize: 13),
                      ),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allTags.map((tag) {
                      final isSelected =
                          _selectedTags.any((t) => t.id == tag.id);
                      return GestureDetector(
                        onTap: () => _toggleTag(tag),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(tag.color)
                                : Color(tag.color).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Color(tag.color),
                              width: 1.5,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Color(tag.color)
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected) ...[
                                const Text('✓ ',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                              ],
                              Text(
                                tag.name,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Color(tag.color),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 15,
        color: Color(0xFF555555),
      ),
    );
  }
}