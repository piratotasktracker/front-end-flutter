import 'package:flutter/material.dart';

class TaskDataCell extends StatelessWidget {
  const TaskDataCell({required this.data, required this.width, this.style, super.key});

  final String data;
  final double width;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(data, style: style, overflow: TextOverflow.ellipsis, maxLines: 1),
    );
  }
}
