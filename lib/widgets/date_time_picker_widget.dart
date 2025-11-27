import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A reusable widget for selecting date and optionally time
/// 
/// This widget provides a clean interface for date/time selection with:
/// - Date picker button that opens a calendar dialog
/// - Time picker button (enabled after date selection)
/// - Clear visual feedback of selected values
/// - Callbacks for date and time changes
class DateTimePickerWidget extends StatelessWidget {
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final Function(DateTime?) onDateChanged;
  final Function(TimeOfDay?) onTimeChanged;
  final bool enableTime;

  const DateTimePickerWidget({
    Key? key,
    this.selectedDate,
    this.selectedTime,
    required this.onDateChanged,
    required this.onTimeChanged,
    this.enableTime = true,
  }) : super(key: key);

  /// Shows the date picker dialog
  Future<void> _showDatePicker(BuildContext context) async {
    final DateTime initialDate = selectedDate ?? DateTime.now();
    final DateTime firstDate = DateTime(2000);
    final DateTime lastDate = DateTime(2100);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onDateChanged(picked);
    }
  }

  /// Shows the time picker dialog
  Future<void> _showTimePicker(BuildContext context) async {
    final TimeOfDay initialTime = selectedTime ?? TimeOfDay.now();

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onTimeChanged(picked);
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date picker button
        InkWell(
          onTap: () => _showDatePicker(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.shade300,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 20,
                  color: selectedDate != null
                      ? Theme.of(context).primaryColor
                      : Colors.grey.shade600,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedDate != null
                        ? _formatDate(selectedDate!)
                        : 'Select date',
                    style: TextStyle(
                      fontSize: 15,
                      color: selectedDate != null
                          ? Colors.black87
                          : Colors.grey.shade600,
                      fontWeight: selectedDate != null
                          ? FontWeight.w500
                          : FontWeight.normal,
                    ),
                  ),
                ),
                if (selectedDate != null)
                  IconButton(
                    icon: Icon(
                      Icons.clear,
                      size: 18,
                      color: Colors.grey.shade600,
                    ),
                    onPressed: () {
                      onDateChanged(null);
                      onTimeChanged(null);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
        ),
        
        // Time picker button (enabled after date selection)
        if (enableTime) ...[
          const SizedBox(height: 12),
          InkWell(
            onTap: selectedDate != null ? () => _showTimePicker(context) : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: selectedDate != null
                      ? Colors.grey.shade300
                      : Colors.grey.shade200,
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
                color: selectedDate != null ? null : Colors.grey.shade50,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 20,
                    color: selectedDate != null
                        ? (selectedTime != null
                            ? Theme.of(context).primaryColor
                            : Colors.grey.shade600)
                        : Colors.grey.shade400,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      selectedTime != null
                          ? _formatTime(selectedTime!)
                          : 'Select time (optional)',
                      style: TextStyle(
                        fontSize: 15,
                        color: selectedDate != null
                            ? (selectedTime != null
                                ? Colors.black87
                                : Colors.grey.shade600)
                            : Colors.grey.shade400,
                        fontWeight: selectedTime != null
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (selectedTime != null)
                    IconButton(
                      icon: Icon(
                        Icons.clear,
                        size: 18,
                        color: Colors.grey.shade600,
                      ),
                      onPressed: () => onTimeChanged(null),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
