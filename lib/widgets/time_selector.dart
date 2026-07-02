import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TimeSelector extends StatefulWidget {
  // 接收外部傳入的時間
  final DateTime selectedDateTime;
  // 當使用者手動修改時間時，通知外部
  final ValueChanged<DateTime>
  onTimeSelected;

  const TimeSelector({
    super.key,
    required this.selectedDateTime,
    required this.onTimeSelected,
  });

  @override
  State<TimeSelector> createState() =>
      _TimeSelectorState();
}

class _TimeSelectorState
    extends State<TimeSelector> {
  Future<void> _selectDate() async {
    final DateTime? picked =
        await showDatePicker(
          context: context,
          initialDate:
              widget.selectedDateTime,
          firstDate: DateTime(1900),
          lastDate: DateTime(2100),
        );
    if (picked != null) {
      final newTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        widget.selectedDateTime.hour,
        widget.selectedDateTime.minute,
      );
      widget.onTimeSelected(
        newTime,
      ); // 通知父層
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked =
        await showTimePicker(
          context: context,
          initialTime:
              TimeOfDay.fromDateTime(
                widget.selectedDateTime,
              ),
        );
    if (picked != null) {
      final newTime = DateTime(
        widget.selectedDateTime.year,
        widget.selectedDateTime.month,
        widget.selectedDateTime.day,
        picked.hour,
        picked.minute,
      );
      widget.onTimeSelected(
        newTime,
      ); // 通知父層
    }
  }

  @override
  Widget build(BuildContext context) {
    // 格式化顯示時間
    String formatted = DateFormat(
      'yyyy-MM-dd HH:mm',
    ).format(widget.selectedDateTime);

    return Row(
      children: [
        Expanded(
          child: Text(
            '當地時間: $formatted',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        IconButton(
          onPressed: _selectDate,
          icon: const Icon(
            Icons.calendar_today,
          ),
        ),
        IconButton(
          onPressed: _selectTime,
          icon: const Icon(
            Icons.access_time,
          ),
        ),
      ],
    );
  }
}
