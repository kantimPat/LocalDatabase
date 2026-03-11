import 'package:flutter/material.dart';
import 'package:flutter_localdb/model/note_model.dart';
import 'package:flutter_localdb/services/database_helper.dart';
import 'package:flutter_localdb/screens/note_form_screen.dart';
import 'package:intl/intl.dart';

const List<Color> _cardAccents = [
  Color(0xFFFF6B9D),
  Color(0xFF6ECFFF),
  Color(0xFF5CE0A0),
  Color(0xFFFFD166),
  Color(0xFFB06EFF),
  Color(0xFFFF8C5A),
];

class NoteDetailScreen extends StatefulWidget {
  final int noteId;
  const NoteDetailScreen({super.key, required this.noteId});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  Note? _note;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNote();
  }

  Future<void> _loadNote() async {
    final note = await DatabaseHelper.instance.getNoteById(widget.noteId);
    if (mounted) setState(() { _note = note; _isLoading = false; });
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(children: [
          Text('🗑️ ', style: TextStyle(fontSize: 24)),
          Text('ลบบันทึก',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        ]),
        content: const Text('ต้องการลบบันทึกนี้ใช่หรือไม่?'),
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
    if (confirm == true) {
      await DatabaseHelper.instance.deleteNote(widget.noteId);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMMM yyyy, HH:mm', 'th');

    return Scaffold(
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF6B9D)))
          : _note == null
              ? const Center(child: Text('ไม่พบบันทึก'))
              : _buildContent(fmt),
    );
  }

  Widget _buildContent(DateFormat fmt) {
    final accentColor =
        _cardAccents[(_note!.id ?? 0) % _cardAccents.length];
    final isOverdue = _note!.deadline != null &&
        _note!.deadline!.isBefore(DateTime.now());

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 140,
          pinned: true,
          backgroundColor: accentColor,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Text('✏️', style: TextStyle(fontSize: 20)),
              onPressed: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => NoteFormScreen(note: _note)));
                _loadNote();
              },
            ),
            IconButton(
              icon: const Text('🗑️', style: TextStyle(fontSize: 20)),
              onPressed: _delete,
            ),
            const SizedBox(width: 8),
          ],
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            title: Text(
              _note!.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 20,
                shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentColor, accentColor.withValues(alpha: 0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Center(
                child: Text('📝', style: TextStyle(fontSize: 60, height: 1)),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date info cards
                Row(
                  children: [
                    _infoChip('📅 สร้าง', fmt.format(_note!.createdAt),
                        const Color(0xFFFFD6E7), const Color(0xFFFF6B9D)),
                    if (_note!.deadline != null) ...[
                      const SizedBox(width: 8),
                      _infoChip(
                        isOverdue ? '⚠️ เกินกำหนด' : '⏰ กำหนดส่ง',
                        fmt.format(_note!.deadline!),
                        isOverdue
                            ? const Color(0xFFFFEEEE)
                            : const Color(0xFFEEFFF5),
                        isOverdue
                            ? const Color(0xFFFF5A5A)
                            : const Color(0xFF2ECC71),
                      ),
                    ],
                  ],
                ),
                // Tags
                if (_note!.tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('🏷️ ป้ายกำกับ',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF888888))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _note!.tags
                        .map((tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color:
                                    Color(tag.color).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Color(tag.color), width: 1.5),
                              ),
                              child: Text(
                                tag.name,
                                style: TextStyle(
                                  color: Color(tag.color),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 20),
                // Content
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: accentColor.withValues(alpha: 0.2), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _note!.content.isEmpty
                      ? const Text('ไม่มีรายละเอียด',
                          style: TextStyle(
                              color: Color(0xFFBBBBBB),
                              fontStyle: FontStyle.italic))
                      : Text(
                          _note!.content,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.8,
                            color: Color(0xFF444444),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoChip(String label, String value, Color bg, Color fg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: fg,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(value,
                style: TextStyle(
                    fontSize: 12, color: fg.withValues(alpha: 0.8))),
          ],
        ),
      ),
    );
  }
}