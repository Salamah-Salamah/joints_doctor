import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:joints_doctor/core/resources/color_manager.dart';

typedef TimeChangedCallback = void Function(int hour24, int minute);

class AlarmTimePicker extends StatefulWidget {
  final int initialHour; // 1..12
  final int initialMinute; // 0..59
  final bool initialIsAm;
  final TimeChangedCallback onTimeChanged;

  const AlarmTimePicker({
    Key? key,
    this.initialHour = 6,
    this.initialMinute = 0,
    this.initialIsAm = true,
    required this.onTimeChanged,
  })  : assert(initialHour >= 1 && initialHour <= 12),
        assert(initialMinute >= 0 && initialMinute <= 59),
        super(key: key);

  @override
  State<AlarmTimePicker> createState() => _AlarmTimePickerState();
}

class _AlarmTimePickerState extends State<AlarmTimePicker> {
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late int _hour12; // 1..12
  late int _minute; // 0..59
  late bool _isAm;

  final List<int> _hours = List<int>.generate(12, (i) => i + 1);
  final List<int> _minutes = List<int>.generate(60, (i) => i);

  static const int _loopingSize = 100000;

  @override
  void initState() {
    super.initState();
    _hour12 = widget.initialHour;
    _minute = widget.initialMinute;
    _isAm = widget.initialIsAm;

    final int mid = _loopingSize ~/ 2;
    final int hourStart = mid - (mid % _hours.length) + (_hour12 - 1);
    final int minuteStart = mid - (mid % _minutes.length) + _minute;

    _hourController = FixedExtentScrollController(initialItem: hourStart);
    _minuteController = FixedExtentScrollController(initialItem: minuteStart);

    WidgetsBinding.instance.addPostFrameCallback((_) => _notifyChanged());
  }

  @override
  void didUpdateWidget(covariant AlarmTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialHour != oldWidget.initialHour || widget.initialMinute != oldWidget.initialMinute || widget.initialIsAm != oldWidget.initialIsAm) {
      setState(() {
        _hour12 = widget.initialHour;
        _minute = widget.initialMinute;
        _isAm = widget.initialIsAm;
      });

      final int mid = _loopingSize ~/ 2;
      final int hourStart = mid - (mid % _hours.length) + (_hour12 - 1);
      final int minuteStart = mid - (mid % _minutes.length) + _minute;

      _hourController.jumpToItem(hourStart);
      _minuteController.jumpToItem(minuteStart);

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _notifyChanged();
      });
    }
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  void _notifyChanged() {
    final hour24 = _to24Hour(_hour12, _isAm);
    widget.onTimeChanged(hour24, _minute);
  }

  int _to24Hour(int hour12, bool isAm) => isAm ? hour12 % 12 : (hour12 % 12) + 12;

  Widget _buildWheel<T>({
    required FixedExtentScrollController controller,
    required List<T> items,
    required String Function(T) labelBuilder,
    required ValueChanged<int> onSelectedItemChanged,
    double itemExtent = 48,
    double width = 80,
  }) {
    final textStyle = GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87);
    return SizedBox(
      width: width,
      height: itemExtent * 3.6,
      child: ListWheelScrollView.useDelegate(
        controller: controller,
        itemExtent: itemExtent,
        physics: const FixedExtentScrollPhysics(),
        overAndUnderCenterOpacity: 0.5,
        perspective: 0.003,
        onSelectedItemChanged: onSelectedItemChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            final value = items[index % items.length];
            return Center(child: Text(labelBuilder(value), style: textStyle));
          },
          childCount: _loopingSize,
        ),
      ),
    );
  }

  Widget _buildAmPmToggle() {
    final base = GoogleFonts.cairo(fontSize: 14, fontWeight: FontWeight.w700);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isAm = true;
              _notifyChanged();
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: _isAm ? ColorManager.ligthBlue.withOpacity(0.18) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
            child: Text('AM', style: base.copyWith(color: _isAm ? ColorManager.blue : Colors.black54)),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            setState(() {
              _isAm = false;
              _notifyChanged();
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: !_isAm ? ColorManager.ligthBlue.withOpacity(0.18) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
            child: Text('PM', style: base.copyWith(color: !_isAm ? ColorManager.blue : Colors.black54)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final double wheelWidth = (w * 0.24).clamp(70.0, 120.0);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildAmPmToggle(),
        const SizedBox(width: 12),
        _buildWheel<int>(
          controller: _minuteController,
          items: _minutes,
          labelBuilder: (m) => m.toString().padLeft(2, '0'),
          onSelectedItemChanged: (index) {
            setState(() {
              _minute = _minutes[index % _minutes.length];
            });
            _notifyChanged();
          },
          itemExtent: 44,
          width: wheelWidth,
        ),
        const SizedBox(width: 8),
        Text(':', style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        _buildWheel<int>(
          controller: _hourController,
          items: _hours,
          labelBuilder: (h) => h.toString(),
          onSelectedItemChanged: (index) {
            setState(() {
              _hour12 = _hours[index % _hours.length];
            });
            _notifyChanged();
          },
          itemExtent: 44,
          width: wheelWidth,
        ),
      ],
    );
  }
}
