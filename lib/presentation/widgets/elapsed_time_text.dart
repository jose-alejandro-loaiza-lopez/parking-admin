import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/utils/formatters.dart';

/// Muestra el tiempo transcurrido y se actualiza cada segundo.
///
/// Aísla el `setState` periódico para que la lista completa no se reconstruya
/// cada segundo (patrón de observador local).
class ElapsedTimeText extends StatefulWidget {
  const ElapsedTimeText({
    super.key,
    required this.checkIn,
    this.style,
    this.showIcon = false,
  });

  final DateTime checkIn;
  final TextStyle? style;
  final bool showIcon;

  @override
  State<ElapsedTimeText> createState() => _ElapsedTimeTextState();
}

class _ElapsedTimeTextState extends State<ElapsedTimeText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.checkIn);
    final text = Text(Formatters.duration(elapsed), style: widget.style);

    if (!widget.showIcon) return text;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        text,
        const SizedBox(width: 4),
        Icon(Icons.timer, size: 14, color: widget.style?.color),
      ],
    );
  }
}
