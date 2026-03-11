import 'package:flutter/material.dart';
import 'package:flutter_localdb/model/note_model.dart';
import 'package:flutter_localdb/services/database_helper.dart';
import 'package:flutter_localdb/screens/note_detail_screen.dart';
import 'package:flutter_localdb/screens/note_form_screen.dart';
import 'package:flutter_localdb/screens/tag_manager_screen.dart';
import 'package:flutter_localdb/widgets/note_card.dart';

class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen> {
  List<Note> _notes = [];
  List<Tag> _allTags = [];
  Tag? _selectedTag;
  bool _isLoading = true;

  // Pastel colors for tag filter chips

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    final notes =
        await DatabaseHelper.instance.getAllNotes(tagId: _selectedTag?.id);
    final tags = await DatabaseHelper.instance.getAllTags();
    if (mounted) {
      setState(() {
        _notes = notes;
        _allTags = tags;
        _isLoading = false;
      });
    }
  }

  void _filterByTag(Tag? tag) {
    setState(() => _selectedTag = tag);
    _refresh();
  }

  Future<void> _deleteNote(Note note) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Text('🗑️ ', style: TextStyle(fontSize: 24)),
            Text('ลบบันทึก',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        content: Text('ต้องการลบ "${note.title}" ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF5A5A)),
            child: const Text('ลบเลย'),
          ),
        ],
      ),
    );
    if (confirm == true && note.id != null) {
      await DatabaseHelper.instance.deleteNote(note.id!);
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          if (_allTags.isNotEmpty) _buildTagFilter(),
          _buildNoteList(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const NoteFormScreen()));
          _refresh();
        },
        icon: const Text('✏️', style: TextStyle(fontSize: 18)),
        label: const Text('บันทึกใหม่',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      backgroundColor: const Color(0xFFFFF8FC),
      elevation: 0,
      expandedHeight: 100,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text('🌸 ', style: TextStyle(fontSize: 22)),
            const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('บันทึกของฉัน',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2D2D2D),
                      height: 1.1,
                    )),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const TagManagerScreen()));
                _refresh();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD6E7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🏷️', style: TextStyle(fontSize: 14)),
                    SizedBox(width: 4),
                    Text('แท็ก',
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
      ),
    );
  }

  Widget _buildTagFilter() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 52,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _tagFilterChip(null, '✨ ทั้งหมด', const Color(0xFFFFD6E7),
                const Color(0xFFFF6B9D)),
            ..._allTags.asMap().entries.map((e) {
              final tag = e.value;
              final bg = Color(tag.color).withValues(alpha: 0.2);
              final fg = Color(tag.color);
              return _tagFilterChip(tag, tag.name, bg, fg);
            }),
          ],
        ),
      ),
    );
  }

  Widget _tagFilterChip(Tag? tag, String label, Color bg, Color fg) {
    final isSelected =
        tag == null ? _selectedTag == null : _selectedTag?.id == tag.id;
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 4, top: 4),
      child: GestureDetector(
        onTap: () =>
            _filterByTag(tag == null ? null : (_selectedTag?.id == tag.id ? null : tag)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? fg : bg,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [BoxShadow(color: fg.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
                : [],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : fg,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoteList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFFFF6B9D)),
              SizedBox(height: 12),
              Text('กำลังโหลด...', style: TextStyle(color: Color(0xFFFF6B9D))),
            ],
          ),
        ),
      );
    }

    if (_notes.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('📝', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text(
                _selectedTag != null
                    ? 'ไม่มีบันทึกในแท็กนี้'
                    : 'ยังไม่มีบันทึกเลย\nกด ✏️ เพื่อเริ่มเขียน!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFBBAFB8),
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = _notes[index];
            return NoteCard(
              note: note,
              index: index,
              onTap: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => NoteDetailScreen(noteId: note.id!)));
                _refresh();
              },
              onDelete: () => _deleteNote(note),
              onEdit: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => NoteFormScreen(note: note)));
                _refresh();
              },
            );
          },
          childCount: _notes.length,
        ),
      ),
    );
  }
}