import 'package:flutter/material.dart';
import 'package:flutter_localdb/model/note_model.dart';
import 'package:intl/intl.dart';

// Pastel card colors cycling
const List<Color> _cardColors = [
  Color(0xFFFFF0F7),
  Color(0xFFEFF8FF),
  Color(0xFFF0FFF4),
  Color(0xFFFFFBEA),
  Color(0xFFF5F0FF),
  Color(0xFFFFF5F0),
];

const List<Color> _cardAccents = [
  Color(0xFFFF6B9D),
  Color(0xFF6ECFFF),
  Color(0xFF5CE0A0),
  Color(0xFFFFD166),
  Color(0xFFB06EFF),
  Color(0xFFFF8C5A),
];

class NoteCard extends StatelessWidget {
  final Note note;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const NoteCard({
    super.key,
    required this.note,
    required this.index,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = _cardColors[index % _cardColors.length];
    final accentColor = _cardAccents[index % _cardAccents.length];
    final fmt = DateFormat('d MMM yy', 'th');
    final isOverdue =
        note.deadline != null && note.deadline!.isBefore(DateTime.now());

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: accentColor.withValues(alpha: 0.3), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Accent top bar
              Container(
                height: 5,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Color(0xFF2D2D2D),
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PopupMenuButton(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(children: [
                                Text('✏️', style: TextStyle(fontSize: 16)),
                                SizedBox(width: 8),
                                Text('แก้ไข',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w600)),
                              ]),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(children: [
                                Text('🗑️', style: TextStyle(fontSize: 16)),
                                SizedBox(width: 8),
                                Text('ลบ',
                                    style: TextStyle(
                                        color: Colors.red,
                                        fontWeight: FontWeight.w600)),
                              ]),
                            ),
                          ],
                          onSelected: (v) {
                            if (v == 'edit') onEdit();
                            if (v == 'delete') onDelete();
                          },
                          icon: Icon(Icons.more_horiz,
                              color: accentColor, size: 20),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                    if (note.content.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        note.content,
                        style: const TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 13,
                          height: 1.5,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    // Bottom row: dates + tags
                    Row(
                      children: [
                        // Created date
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('📅',
                                  style: TextStyle(fontSize: 10)),
                              const SizedBox(width: 3),
                              Text(
                                fmt.format(note.createdAt),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: accentColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Deadline
                        if (note.deadline != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isOverdue
                                  ? const Color(0xFFFFEEEE)
                                  : const Color(0xFFEEFFF5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(isOverdue ? '⚠️' : '⏰',
                                    style: const TextStyle(fontSize: 10)),
                                const SizedBox(width: 3),
                                Text(
                                  fmt.format(note.deadline!),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isOverdue
                                        ? const Color(0xFFFF5A5A)
                                        : const Color(0xFF2ECC71),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const Spacer(),
                        // Tags
                        if (note.tags.isNotEmpty)
                          Wrap(
                            spacing: 4,
                            children: note.tags.take(2).map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Color(tag.color).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  tag.name,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(tag.color),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}