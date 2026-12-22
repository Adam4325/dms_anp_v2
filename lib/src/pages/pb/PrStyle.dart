part of 'PrCreateTab.dart';

const _prPrimary = Color(0xFFFF8C69);
const _prLight = Color(0xFFFFF4E6);
const _prAccent = Color(0xFFFFB347);
const _prDark = Color(0xFFE07B39);
const _prBackground = Color(0xFFFFFAF5);
const _prCard = Color(0xFFFFF8F0);
const _prShadow = Color(0x20FF8C69);
const _prBorder = Color(0x73FFB347);

InputDecoration _prInput(
  String label, {
  IconData? icon,
  String? suffix,
  bool requiredField = false,
}) =>
    InputDecoration(
      label: requiredField
          ? Text.rich(TextSpan(
              text: label,
              children: const [
                TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
              ],
            ))
          : Text(label),
      suffixText: suffix,
      prefixIcon: icon == null ? null : Icon(icon, color: _prPrimary, size: 20),
      filled: true,
      fillColor: _prBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: _prFieldBorder(_prBorder),
      enabledBorder: _prFieldBorder(_prBorder),
      focusedBorder: _prFieldBorder(_prPrimary, width: 2),
    );

OutlineInputBorder _prFieldBorder(Color color, {double width = 1}) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );

Widget _prButton(
  String label,
  VoidCallback? onPressed, {
  IconData? icon,
  Color color = _prPrimary,
}) {
  final style = ElevatedButton.styleFrom(
    elevation: 0,
    backgroundColor: color,
    foregroundColor: Colors.white,
    disabledForegroundColor: Colors.white70,
    shadowColor: Colors.transparent,
    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );
  return icon == null
      ? ElevatedButton(onPressed: onPressed, style: style, child: Text(label))
      : ElevatedButton.icon(
          onPressed: onPressed,
          style: style,
          icon: Icon(icon, size: 16),
          label: Text(label),
        );
}

class _PrCard extends StatelessWidget {
  final String title;
  final String? status;
  final IconData? icon;
  final bool form;
  final List<Widget> children;

  const _PrCard({
    required this.title,
    required this.children,
    this.status,
    this.icon,
    this.form = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = form ? 16.0 : 10.0;
    return Container(
      margin: EdgeInsets.only(bottom: form ? 16 : 8),
      decoration: BoxDecoration(
        color: _prCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _prBorder),
        boxShadow: const [BoxShadow(color: _prShadow, blurRadius: 6)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: _prLight,
            padding: EdgeInsets.all(form ? 14 : 10),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: _prPrimary, size: 20),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: _prDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (status != null && status!.isNotEmpty)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _prBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(status!,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(form ? 14 : 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

Widget _prValue(String label, Object? value) {
  final text = value?.toString().trim() ?? '';
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
            flex: 2, child: Text(label, style: const TextStyle(fontSize: 12))),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text(':', style: TextStyle(fontSize: 12)),
        ),
        Expanded(
          flex: 3,
          child: Text(text.isEmpty ? '-' : text,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        ),
      ],
    ),
  );
}

Widget _prEmpty(String message) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 40, color: Colors.grey.shade500),
          const SizedBox(height: 8),
          Text(message,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
        ],
      ),
    );
