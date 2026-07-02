import 'package:flutter/material.dart';

class DunjiaElementBox
    extends StatelessWidget {
  // ═══ 必須先聲明所有欄位 ═══
  final String?
  label; // ← 【關鍵修改】加上 ? 號，表示它可以是 null！
  final String value;
  final Color? valueColor;
  final double valueFontSize;
  final bool isLarge;
  final Widget? customWidget;

  // ═══ 然後才是構造函數 ═══
  const DunjiaElementBox({
    Key? key,
    required this.value,
    this.label, // ← 現在這裡絕對不會有紅線了
    this.valueColor,
    this.valueFontSize = 10,
    this.isLarge = false,
    this.customWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final border = isLarge
        ? null
        : Border.all(
            color: Colors.grey.shade300,
            width: 0.5,
          );

    return Container(
      decoration: BoxDecoration(
        border: border,
      ),
      padding: EdgeInsets.all(
        isLarge ? 0 : 2,
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          if (label != null && !isLarge)
            Text(
              label!,
              style: TextStyle(
                fontSize: 8,
                color: Colors.grey[600],
              ),
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
            ),
          if (customWidget != null)
            Expanded(
              child: Center(
                child: customWidget!,
              ),
            )
          else
            Text(
              value,
              style: TextStyle(
                fontSize: isLarge
                    ? valueFontSize
                    : valueFontSize * 0.9,
                color:
                    valueColor ??
                    Colors.black87,
                fontWeight: isLarge
                    ? FontWeight.w900
                    : FontWeight.normal,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
