import 'package:material_ui/material_ui.dart';

/// Menampilkan dialog input alasan; mengembalikan teks terpangkas atau `null`
/// bila dibatalkan. Validasi diserahkan lewat [validator] (mis. minimal 5
/// karakter untuk BR-7/BR-8).
Future<String?> showReasonDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String helper,
  required String confirmLabel,
  required String? Function(String?) validator,
}) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext _) => _ReasonDialog(
      title: title,
      label: label,
      helper: helper,
      confirmLabel: confirmLabel,
      validator: validator,
    ),
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.label,
    required this.helper,
    required this.confirmLabel,
    required this.validator,
  });

  final String title;
  final String label;
  final String helper;
  final String confirmLabel;
  final String? Function(String?) validator;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String? error = widget.validator(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_error != null) {
            setState(() => _error = null);
          }
        },
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
