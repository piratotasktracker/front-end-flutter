import 'package:calendar_date_picker2/calendar_date_picker2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_button.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_dialog.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_icon.dart';
import 'package:front_end_flutter_tracker/presentation/components/app_text_field.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/colors.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Date selection in the [AppDialog] shell, built on calendar_date_picker2 and
/// styled after the design's calendar dialog.
///
/// [AppDateDialog.single] closes with a [DateTime], [AppDateDialog.range] with
/// a [DateTimeRange]; both close with null when cancelled.
class AppDateDialog extends StatefulWidget {
  AppDateDialog.single({
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
    this.title,
    super.key,
  })  : _type = CalendarDatePicker2Type.single,
        _initial = [initialDate],
        firstDate = firstDate ?? DateTime(2000),
        lastDate = lastDate ?? DateTime(2100);

  AppDateDialog.range({
    DateTimeRange? initialRange,
    DateTime? firstDate,
    DateTime? lastDate,
    this.title,
    super.key,
  })  : _type = CalendarDatePicker2Type.range,
        _initial = [initialRange?.start, initialRange?.end],
        firstDate = firstDate ?? DateTime(2000),
        lastDate = lastDate ?? DateTime(2100);

  final CalendarDatePicker2Type _type;
  final List<DateTime?> _initial;
  final DateTime firstDate;
  final DateTime lastDate;

  /// Defaults to "Date selection" or "Period selection".
  final String? title;

  static Future<DateTime?> pickDate(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) =>
      showDialog<DateTime>(
        context: context,
        barrierColor: AppDialog.barrierColor,
        builder: (_) => AppDateDialog.single(initialDate: initialDate, firstDate: firstDate, lastDate: lastDate),
      );

  static Future<DateTimeRange?> pickRange(
    BuildContext context, {
    DateTimeRange? initialRange,
    DateTime? firstDate,
    DateTime? lastDate,
  }) =>
      showDialog<DateTimeRange>(
        context: context,
        barrierColor: AppDialog.barrierColor,
        builder: (_) => AppDateDialog.range(initialRange: initialRange, firstDate: firstDate, lastDate: lastDate),
      );

  @override
  State<AppDateDialog> createState() => _AppDateDialogState();
}

class _AppDateDialogState extends State<AppDateDialog> {
  late List<DateTime?> _value = widget._initial.whereType<DateTime>().toList();

  bool get _isRange => widget._type == CalendarDatePicker2Type.range;

  bool get _complete => _isRange ? _value.length == 2 : _value.length == 1;

  void _confirm() {
    final dates = _value.whereType<DateTime>().toList();
    Navigator.of(context).pop(_isRange ? DateTimeRange(start: dates[0], end: dates[1]) : dates[0]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = DependencyInjectionManager.sl<IAppColorScheme>();
    final locale = Localizations.localeOf(context).toString();
    final day = AppTypography.bodyMedium(color: colors.mono001).copyWith(fontWeight: FontWeight.w400);
    final selected = day.copyWith(color: colors.mono0014);
    const radius = BorderRadius.all(Radius.circular(6));

    return AppDialog(
      title: widget.title ?? (_isRange ? l10n.select_period : l10n.select_date),
      size: AppDialogSize.small,
      actions: [
        AppButton.outlined(
          label: l10n.cancel,
          size: AppButtonSize.large,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
        AppButton.filled(
          label: l10n.ok,
          size: AppButtonSize.large,
          expand: true,
          onPressed: _complete ? _confirm : null,
        ),
      ],
      child: CalendarDatePicker2(
        value: _value,
        onValueChanged: (dates) => setState(() => _value = dates),
        config: CalendarDatePicker2Config(
          calendarType: widget._type,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          firstDayOfWeek: 1,
          controlsHeight: 44,
          controlsTextStyle: day,
          weekdayLabelTextStyle: day.copyWith(fontWeight: FontWeight.w500),
          dayTextStyle: day,
          todayTextStyle: day,
          selectedDayTextStyle: selected,
          selectedRangeDayTextStyle: selected,
          selectedDayHighlightColor: colors.main001,
          selectedRangeHighlightColor: colors.main001,
          disabledDayTextStyle: day.copyWith(color: colors.mono008),
          yearTextStyle: day,
          selectedYearTextStyle: selected,
          monthTextStyle: day,
          selectedMonthTextStyle: selected,
          dayBorderRadius: radius,
          yearBorderRadius: radius,
          monthBorderRadius: radius,
          lastMonthIcon: AppIcon('caret-left-fill', color: colors.mono001),
          nextMonthIcon: AppIcon('caret-right-fill', color: colors.mono001),
          customModePickerIcon: const SizedBox.shrink(),
          modePickerTextHandler: ({required monthDate, isMonthPicker}) => isMonthPicker == true
              ? DateFormat.MMMM(locale).format(monthDate)
              : DateFormat.y(locale).format(monthDate),
          // The design outlines today when it is not selected.
          dayBuilder: ({required date, textStyle, decoration, isSelected, isDisabled, isToday}) =>
              isToday == true && isSelected != true
                  ? Container(
                      decoration:
                          BoxDecoration(border: Border.all(color: colors.main001, width: 1.66), borderRadius: radius),
                      alignment: Alignment.center,
                      child: Text(MaterialLocalizations.of(context).formatDecimal(date.day), style: textStyle),
                    )
                  : null,
        ),
      ),
    );
  }
}

/// A read-only field showing a date; tapping it opens [AppDateDialog.single].
class AppDateField extends StatefulWidget {
  const AppDateField({
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder,
    this.isRequired = false,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final String? label;
  final String? placeholder;
  final bool isRequired;
  final bool enabled;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  State<AppDateField> createState() => _AppDateFieldState();
}

class _AppDateFieldState extends State<AppDateField> {
  late final _controller = TextEditingController(text: _format(widget.value));

  static String _format(DateTime? date) => date == null ? '' : DateFormat('dd.MM.yyyy').format(date);

  @override
  void didUpdateWidget(AppDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.text = _format(widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await AppDateDialog.pickDate(
      context,
      initialDate: widget.value,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );
    if (picked != null) {
      widget.onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: _controller,
      label: widget.label,
      placeholder: widget.placeholder,
      isRequired: widget.isRequired,
      enabled: widget.enabled,
      readOnly: true,
      onTap: widget.enabled ? _pick : null,
      suffix: const Padding(
        padding: EdgeInsets.only(right: 12),
        child: AppIcon('calendar-blank-fill', size: 20),
      ),
    );
  }
}
