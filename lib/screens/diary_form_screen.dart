import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/diary_entry.dart';

class DiaryFormScreen extends StatefulWidget {
  final DiaryEntry? entry;
  final bool isViewOnly;

  const DiaryFormScreen({super.key, this.entry, this.isViewOnly = false});

  @override
  State<DiaryFormScreen> createState() => _DiaryFormScreenState();
}

class _DiaryFormScreenState extends State<DiaryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedMood;
  bool _isLoading = false;

  final List<String> _moods = [
    'Happy',
    'Sad',
    'Excited',
    'Calm',
    'Angry',
    'Love',
    'Tired',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      _titleController.text = widget.entry!.title;
      _contentController.text = widget.entry!.content;
      _selectedDate = widget.entry!.date;
      _selectedMood = widget.entry!.mood;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveDiaryEntry() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final diaryData = {
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'date': Timestamp.fromDate(_selectedDate),
        'mood': _selectedMood,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (widget.entry == null) {
        // Create new entry
        diaryData['createdAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance
            .collection('diaries')
            .doc(user.uid)
            .collection('entries')
            .add(diaryData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Diary entry created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Update existing entry
        await FirebaseFirestore.instance
            .collection('diaries')
            .doc(user.uid)
            .collection('entries')
            .doc(widget.entry!.id)
            .update(diaryData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Diary entry updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving entry: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getMoodEmoji(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😢';
      case 'excited':
        return '🎉';
      case 'calm':
        return '😌';
      case 'angry':
        return '😠';
      case 'love':
        return '❤️';
      case 'tired':
        return '😴';
      default:
        return '😊';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.entry != null;
    final title =
        widget.isViewOnly
            ? 'View Entry'
            : isEditing
            ? 'Edit Entry'
            : 'New Entry';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (!widget.isViewOnly)
            TextButton(
              onPressed: _isLoading ? null : _saveDiaryEntry,
              child:
                  _isLoading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : Text(
                        isEditing ? 'Update' : 'Save',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          if (widget.isViewOnly)
            IconButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => DiaryFormScreen(entry: widget.entry),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Selection
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Date'),
                  subtitle: Text(
                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  ),
                  trailing:
                      widget.isViewOnly
                          ? null
                          : const Icon(Icons.chevron_right),
                  onTap: widget.isViewOnly ? null : _selectDate,
                ),
              ),
              const SizedBox(height: 16),

              // Mood Selection
              Text(
                'Mood',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child:
                      widget.isViewOnly
                          ? _selectedMood != null
                              ? Row(
                                children: [
                                  Text(
                                    _getMoodEmoji(_selectedMood!),
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _selectedMood!,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                ],
                              )
                              : const Text('No mood selected')
                          : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children:
                                _moods.map((mood) {
                                  final isSelected = _selectedMood == mood;
                                  return FilterChip(
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(_getMoodEmoji(mood)),
                                        const SizedBox(width: 4),
                                        Text(mood),
                                      ],
                                    ),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedMood = selected ? mood : null;
                                      });
                                    },
                                    backgroundColor:
                                        isSelected
                                            ? Theme.of(
                                              context,
                                            ).colorScheme.primaryContainer
                                            : null,
                                    selectedColor:
                                        Theme.of(
                                          context,
                                        ).colorScheme.primaryContainer,
                                  );
                                }).toList(),
                          ),
                ),
              ),
              const SizedBox(height: 16),

              // Title Field
              Text(
                'Title',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                readOnly: widget.isViewOnly,
                decoration: InputDecoration(
                  hintText: 'Enter a title for your diary entry...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: widget.isViewOnly,
                  fillColor:
                      widget.isViewOnly
                          ? Theme.of(
                            context,
                          ).colorScheme.surfaceVariant.withOpacity(0.3)
                          : null,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Content Field
              Text(
                'Content',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _contentController,
                readOnly: widget.isViewOnly,
                maxLines: widget.isViewOnly ? null : 12,
                minLines: widget.isViewOnly ? null : 8,
                decoration: InputDecoration(
                  hintText: 'Write your diary entry here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignLabelWithHint: true,
                  filled: widget.isViewOnly,
                  fillColor:
                      widget.isViewOnly
                          ? Theme.of(
                            context,
                          ).colorScheme.surfaceVariant.withOpacity(0.3)
                          : null,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter some content';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Save Button (only show if not view only)
              if (!widget.isViewOnly)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _saveDiaryEntry,
                    icon:
                        _isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                            : Icon(isEditing ? Icons.update : Icons.save),
                    label: Text(isEditing ? 'Update Entry' : 'Save Entry'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
