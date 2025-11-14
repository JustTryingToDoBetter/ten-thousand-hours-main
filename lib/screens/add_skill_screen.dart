import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/dashboard_provider.dart';

class AddSkillScreen extends ConsumerStatefulWidget {
  const AddSkillScreen({super.key});

  @override
  ConsumerState<AddSkillScreen> createState() => _AddSkillScreenState();
}

class _AddSkillScreenState extends ConsumerState<AddSkillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  
  String _selectedCategory = 'General';
  String _selectedEmoji = '🎯';
  int _selectedColor = 0xFF00BCD4; // Cyan default

  final List<String> _categories = [
    'General',
    'Music',
    'Art',
    'Sports',
    'Language',
    'Technology',
    'Business',
    'Writing',
    'Other',
  ];

  final List<Map<String, dynamic>> _emojiOptions = [
    {'emoji': '🎯', 'label': 'Target'},
    {'emoji': '🎨', 'label': 'Art'},
    {'emoji': '🎵', 'label': 'Music'},
    {'emoji': '🎸', 'label': 'Guitar'},
    {'emoji': '🎹', 'label': 'Piano'},
    {'emoji': '⚽', 'label': 'Sports'},
    {'emoji': '💻', 'label': 'Coding'},
    {'emoji': '📚', 'label': 'Reading'},
    {'emoji': '✍️', 'label': 'Writing'},
    {'emoji': '🗣️', 'label': 'Speaking'},
    {'emoji': '🎭', 'label': 'Theater'},
    {'emoji': '📷', 'label': 'Photo'},
    {'emoji': '🎮', 'label': 'Gaming'},
    {'emoji': '🏃', 'label': 'Running'},
    {'emoji': '🧘', 'label': 'Yoga'},
    {'emoji': '🍳', 'label': 'Cooking'},
  ];

  final List<Map<String, dynamic>> _colorOptions = [
    {'color': 0xFF00BCD4, 'name': 'Cyan'},
    {'color': 0xFFE91E63, 'name': 'Pink'},
    {'color': 0xFF9C27B0, 'name': 'Purple'},
    {'color': 0xFF673AB7, 'name': 'Deep Purple'},
    {'color': 0xFF3F51B5, 'name': 'Indigo'},
    {'color': 0xFF2196F3, 'name': 'Blue'},
    {'color': 0xFF03A9F4, 'name': 'Light Blue'},
    {'color': 0xFF00BCD4, 'name': 'Cyan'},
    {'color': 0xFF009688, 'name': 'Teal'},
    {'color': 0xFF4CAF50, 'name': 'Green'},
    {'color': 0xFF8BC34A, 'name': 'Light Green'},
    {'color': 0xFFFFEB3B, 'name': 'Yellow'},
    {'color': 0xFFFFC107, 'name': 'Amber'},
    {'color': 0xFFFF9800, 'name': 'Orange'},
    {'color': 0xFFFF5722, 'name': 'Deep Orange'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _saveSkill() {
    if (_formKey.currentState!.validate()) {
      ref.read(dashboardProvider.notifier).addSkill(
            _nameController.text.trim(),
            _selectedCategory,
            _selectedEmoji,
            _selectedColor,
          );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add New Skill',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // Skill Name Input
              Text(
                'Skill Name',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'e.g., Guitar Playing',
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a skill name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Category Selection
              Text(
                'Category',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((category) {
                  final isSelected = _selectedCategory == category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    selectedColor: theme.colorScheme.primary.withOpacity(0.3),
                    labelStyle: GoogleFonts.inter(
                      color: isSelected ? theme.colorScheme.primary : Colors.white70,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              // Emoji Selection
              Text(
                'Choose an Icon',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _emojiOptions.length,
                itemBuilder: (context, index) {
                  final emojiData = _emojiOptions[index];
                  final emoji = emojiData['emoji'] as String;
                  final isSelected = _selectedEmoji == emoji;
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedEmoji = emoji;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected 
                            ? theme.colorScheme.primary.withOpacity(0.2)
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected 
                              ? theme.colorScheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // Color Selection
              Text(
                'Choose a Color',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _colorOptions.map((colorData) {
                  final colorValue = colorData['color'] as int;
                  final isSelected = _selectedColor == colorValue;
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedColor = colorValue;
                      });
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Color(colorValue),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Color(colorValue).withOpacity(0.5),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check, color: Colors.white)
                          : null,
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 48),

              // Preview Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(_selectedColor).withOpacity(0.2),
                      Color(_selectedColor).withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Color(_selectedColor).withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Color(_selectedColor).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          _selectedEmoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _nameController.text.isEmpty 
                                ? 'Skill Name' 
                                : _nameController.text,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _selectedCategory,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _saveSkill,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Add Skill',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
