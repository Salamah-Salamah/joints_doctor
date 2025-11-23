// lib/src/pages/notes_page.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:joints_doctor/core/models/note_model.dart';
import 'package:joints_doctor/core/services/storage_service.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<NoteModel> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      final notes = StorageService.getAllNotes();
      setState(() {
        _notes = notes.reversed.toList(); // show newest first
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('حدث خطأ أثناء تحميل الملاحظات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _addNote() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => const _NoteDialog(),
    );

    if (result != null) {
      try {
        final note = NoteModel.createNew(
          title: result['title']!,
          body: result['body']!,
        );

        await StorageService.saveNote(note);
        await _loadNotes();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إضافة الملاحظة بنجاح'),
              backgroundColor: ColorManager.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ أثناء إضافة الملاحظة: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _editNote(NoteModel note) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _NoteDialog(
        initialTitle: note.title,
        initialBody: note.body,
      ),
    );

    if (result != null) {
      try {
        final updatedNote = note.copyWith(
          title: result['title']!,
          body: result['body']!,
          updatedDate: DateTime.now(),
        );

        await StorageService.updateNote(updatedNote);
        await _loadNotes();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم تعديل الملاحظة بنجاح'),
              backgroundColor: ColorManager.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ أثناء تعديل الملاحظة: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteNote(NoteModel note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            'حذف الملاحظة',
            style:
                GoogleFonts.cairo(fontWeight: ui.FontWeight.bold, fontSize: 18),
          ),
          content: Text(
            'هل أنت متأكد من حذف الملاحظة "${note.title}"؟',
            style: GoogleFonts.cairo(fontSize: 14),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'إلغاء',
                  style: GoogleFonts.cairo(fontSize: 14),
                )),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text(
                'حذف',
                style: GoogleFonts.cairo(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await StorageService.deleteNote(note.id);
        await _loadNotes();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حذف الملاحظة بنجاح'),
              backgroundColor: ColorManager.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('حدث خطأ أثناء حذف الملاحظة: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showNoteDetails(NoteModel note) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          // Title area: full title (no truncation). If it's long user can scroll vertically.
          title: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 140),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Text(
                note.title,
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                // textDirection: TextDirection.rtl,
              ),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(note.body, style: GoogleFonts.cairo()),
                const SizedBox(height: 16),
                Text(
                  'تاريخ الإنشاء: ${DateFormat('yyyy/MM/dd - HH:mm').format(note.createdDate)}',
                  style:
                      GoogleFonts.cairo(fontSize: 12, color: Colors.grey[600]),
                ),
                if (note.updatedDate != null)
                  Text(
                    'تاريخ التعديل: ${DateFormat('yyyy/MM/dd - HH:mm').format(note.updatedDate!)}',
                    style: GoogleFonts.cairo(
                        fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'إغلاق',
                  style: GoogleFonts.cairo(),
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Scaffold(
        // Top area with gradient & title to match app visual identity
        body: Column(
          children: [
            // header
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 14,
                  bottom: 18,
                  left: 16,
                  right: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [ColorManager.blue, ColorManager.ligthBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                      color: ColorManager.blue.withOpacity(0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 6))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('الملاحظات',
                              style: GoogleFonts.cairo(
                                  color: Colors.white,
                                  fontSize: w * 0.06,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Text('سجل ملاحظاتك الطبية هنا',
                              style: GoogleFonts.cairo(
                                  color: Colors.white70, fontSize: w * 0.035)),
                        ]),
                  ),
                  // add button on header for quick add (animated)
                  Material(
                    color: Colors.white.withOpacity(0.12),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: Navigator.of(context).pop,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: Icon(Icons.arrow_forward,
                            color: Colors.white, size: w * 0.06),
                      ),
                    ),
                  ).animate().scale().fadeIn(),
                ],
              ),
            ),

            // body
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _notes.isEmpty
                      ? _EmptyNotes(onAdd: _addNote)
                      : RefreshIndicator(
                          onRefresh: _loadNotes,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 12),
                            itemCount: _notes.length,
                            itemBuilder: (context, index) {
                              final note = _notes[index];
                              // truncate title to 25 chars for list
                              final displayTitle = note.title.length > 25
                                  ? '${note.title.substring(0, 25)}...'
                                  : note.title;
                              // each item has a tiny staggered animation
                              final int delay = 80 * index;
                              return Animate(
                                effects: [
                                  FadeEffect(
                                      delay: Duration(milliseconds: delay),
                                      duration: 360.ms),
                                  MoveEffect(
                                      begin: const Offset(0, 8),
                                      delay: Duration(milliseconds: delay),
                                      duration: 360.ms),
                                ],
                                child: Card(
                                  elevation: 2,
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => _showNoteDetails(note),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 12),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // left: title/date
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(displayTitle,
                                                    style: GoogleFonts.cairo(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w700)),
                                                const SizedBox(height: 8),
                                                Text(note.body,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.cairo()),
                                                const SizedBox(height: 10),
                                                Text(
                                                  DateFormat(
                                                          'yyyy/MM/dd - HH:mm')
                                                      .format(note.createdDate),
                                                  style: GoogleFonts.cairo(
                                                      fontSize: 12,
                                                      color: Colors.grey[600]),
                                                ),
                                                if (note.updatedDate != null)
                                                  Text(
                                                    'تم التعديل: ${DateFormat('yyyy/MM/dd - HH:mm').format(note.updatedDate!)}',
                                                    style: GoogleFonts.cairo(
                                                        fontSize: 12,
                                                        color:
                                                            Colors.grey[600]),
                                                  ),
                                              ],
                                            ),
                                          ),

                                          // right: actions
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                onPressed: () =>
                                                    _editNote(note),
                                                icon: const Icon(Icons.edit,
                                                    color: ColorManager.blue),
                                              ),
                                              IconButton(
                                                onPressed: () =>
                                                    _deleteNote(note),
                                                icon: const Icon(Icons.delete,
                                                    color: Colors.red),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _addNote,
          backgroundColor: ColorManager.green,
          child: const Icon(
            Icons.add,
            color: Colors.white,
          ),
          tooltip: 'إضافة ملاحظة',
        ),
      ),
    );
  }
}

///// Helper widgets (unchanged except for placement) /////

/// Empty state widget (callable)
class _EmptyNotes extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyNotes({Key? key, required this.onAdd}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_add, size: w * 0.18, color: ColorManager.ligthBlue),
          const SizedBox(height: 12),
          Text('لا توجد ملاحظات حتى الآن',
              style: GoogleFonts.cairo(
                  fontSize: 16, color: ColorManager.ligthBlue)),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(
              Icons.add,
              color: Colors.white,
            ),
            label: Text('إضافة ملاحظة',
                style: GoogleFonts.cairo(color: Colors.white)),
            style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.ligthBlue),
          ).animate().fadeIn().scale(),
        ],
      ),
    );
  }
}

/// Reusable note form field widget — use this anywhere you need a titled text field.
class NoteFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;

  const NoteFormField({
    Key? key,
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.validator,
    this.keyboardType = TextInputType.text,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.cairo(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.cairo(),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}

/// Dialog used for add/edit — use this to reuses NoteFormField.
class _NoteDialog extends StatefulWidget {
  final String? initialTitle;
  final String? initialBody;

  const _NoteDialog({this.initialTitle, this.initialBody});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  final _formKey = GlobalKey<FormState>();
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _bodyController = TextEditingController(text: widget.initialBody ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: AlertDialog(
        title: Text(
            widget.initialTitle == null ? 'إضافة ملاحظة' : 'تعديل ملاحظة',
            style: GoogleFonts.cairo(color: ColorManager.blue)),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              NoteFormField(
                controller: _titleController,
                label: 'العنوان',
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'يرجى إدخال عنوان الملاحظة';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              NoteFormField(
                controller: _bodyController,
                label: 'المحتوى',
                maxLines: 5,
                validator: (v) {
                  if (v == null || v.trim().isEmpty)
                    return 'يرجى إدخال محتوى الملاحظة';
                  return null;
                },
              ),
            ]),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء', style: GoogleFonts.cairo())),
          ElevatedButton(
            onPressed: submitting
                ? null
                : () {
                    if (_formKey.currentState!.validate()) {
                      Navigator.pop(context, {
                        'title': _titleController.text.trim(),
                        'body': _bodyController.text.trim(),
                      });
                    }
                  },
            child: Text('حفظ', style: GoogleFonts.cairo(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: ColorManager.blue),
          ),
        ],
      ),
    );
  }
}
