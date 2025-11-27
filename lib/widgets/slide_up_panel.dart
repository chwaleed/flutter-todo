import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Category options for task cards (UI-only categorization)
enum TaskCategory {
  design('Design', Color(0xFF8B5CF6)),
  development('Development', Color(0xFF3B82F6)),
  meeting('Meeting', Color(0xFFF59E0B)),
  personal('Personal', Color(0xFF10B981)),
  other('Other', Color(0xFF6B7280));

  final String label;
  final Color color;

  const TaskCategory(this.label, this.color);
}

/// Animated slide-up panel for task creation.
/// 
/// Features:
/// - Slides up from the bottom with animation
/// - Semi-transparent backdrop with tap-to-close
/// - Title input field with placeholder text
/// - Category dropdown selector
/// - Submit button to create task
class SlideUpPanel extends StatefulWidget {
  /// Whether the panel is currently open
  final bool isOpen;
  
  /// Callback when the panel should close
  final VoidCallback onClose;
  
  /// Callback when a task is submitted with title and category
  final Function(String title, String category) onSubmit;

  const SlideUpPanel({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.onSubmit,
  });

  @override
  State<SlideUpPanel> createState() => _SlideUpPanelState();
}

class _SlideUpPanelState extends State<SlideUpPanel>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  final TextEditingController _titleController = TextEditingController();
  TaskCategory _selectedCategory = TaskCategory.other;
  final FocusNode _titleFocusNode = FocusNode();


  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppTheme.animationDuration,
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    
    if (widget.isOpen) {
      _animationController.forward();
    }
  }

  @override
  void didUpdateWidget(SlideUpPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _animationController.forward();
        // Focus the title field when panel opens
        Future.delayed(AppTheme.animationDuration, () {
          if (mounted) {
            _titleFocusNode.requestFocus();
          }
        });
      } else {
        _animationController.reverse();
        _resetForm();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _titleController.dispose();
    _titleFocusNode.dispose();
    super.dispose();
  }

  void _resetForm() {
    _titleController.clear();
    setState(() {
      _selectedCategory = TaskCategory.other;
    });
  }

  void _handleSubmit() {
    final title = _titleController.text.trim();
    if (title.isNotEmpty) {
      widget.onSubmit(title, _selectedCategory.label);
      _resetForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        if (!widget.isOpen && _animationController.isDismissed) {
          return const SizedBox.shrink();
        }
        
        return Stack(
          children: [
            // Backdrop
            _buildBackdrop(),
            // Panel
            _buildPanel(context),
          ],
        );
      },
    );
  }

  Widget _buildBackdrop() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onClose,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }


  Widget _buildPanel(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final panelHeight = 280.0 + bottomPadding;
    
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        )),
        child: Container(
          height: panelHeight,
          decoration: const BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 20,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppTheme.horizontalPadding,
              24,
              AppTheme.horizontalPadding,
              bottomPadding + 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Title
                Text(
                  'Add New Task',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                // Title input
                _buildTitleInput(),
                const SizedBox(height: 16),
                // Category dropdown and submit button row
                Row(
                  children: [
                    Expanded(child: _buildCategoryDropdown()),
                    const SizedBox(width: 12),
                    _buildSubmitButton(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitleInput() {
    return TextField(
      controller: _titleController,
      focusNode: _titleFocusNode,
      decoration: InputDecoration(
        hintText: 'What do you need to do?',
        hintStyle: TextStyle(
          color: AppTheme.textMuted.withValues(alpha: 0.7),
          fontSize: 14,
        ),
        filled: true,
        fillColor: AppTheme.backgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          borderSide: const BorderSide(color: AppTheme.accentColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 14,
      ),
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _handleSubmit(),
    );
  }


  Widget _buildCategoryDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskCategory>(
          value: _selectedCategory,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppTheme.textMuted,
          ),
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
          ),
          dropdownColor: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          items: TaskCategory.values.map((category) {
            return DropdownMenuItem<TaskCategory>(
              value: category,
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: category.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(category.label),
                ],
              ),
            );
          }).toList(),
          onChanged: (TaskCategory? value) {
            if (value != null) {
              setState(() {
                _selectedCategory = value;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: _handleSubmit,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppTheme.accentColor,
          borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentColor.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.check,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
