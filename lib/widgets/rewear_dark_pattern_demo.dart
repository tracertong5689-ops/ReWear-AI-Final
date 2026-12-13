import 'package:flutter/material.dart';

/// ReWear AI UX 윤리 교육용 다크패턴 비교.
/// 체크 상태는 화면에서만 변경되며 저장하거나 전송하지 않는다.
class RewearDarkPatternDemo extends StatefulWidget {
  const RewearDarkPatternDemo({super.key});

  @override
  State<RewearDarkPatternDemo> createState() => _RewearDarkPatternDemoState();
}

class _RewearDarkPatternDemoState extends State<RewearDarkPatternDemo> {
  bool _darkChecked = true;
  bool _honestChecked = false;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: ExpansionTile(
        leading: Icon(Icons.psychology_alt_outlined, color: colors.primary),
        title: const Text(
          'UX 윤리 실습: 다크패턴 비교',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: const Text('미리 체크된 선택과 정직한 디자인'),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '1. 다크패턴 예시',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 7),
          _ExamplePanel(
            borderColor: colors.error,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _darkChecked,
                  onChanged: (value) {
                    setState(() => _darkChecked = value ?? false);
                  },
                  title: const Text(
                    '혜택 및 제휴사 광고 정보 수신에 동의합니다.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                Text(
                  '처음부터 선택되어 있어 사용자가 내용을 확인하지 않고 '
                  '넘어가면 원하지 않는 정보 수신에 동의할 수 있다.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '2. 정직한 디자인',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 7),
          _ExamplePanel(
            borderColor: colors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _honestChecked,
                  onChanged: (value) {
                    setState(() => _honestChecked = value ?? false);
                  },
                  title: const Text(
                    '(선택) 새로운 옷과 코디 추천 알림 받기',
                    style: TextStyle(fontSize: 13),
                  ),
                  subtitle: const Text('주 1회 안내 · 언제든지 설정에서 끌 수 있어요.'),
                ),
                Text(
                  '기본값은 선택하지 않은 상태이며, '
                  '알림의 목적과 빈도, 해제 방법을 명확하게 안내한다.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Text(
            '학습용 예시입니다. 체크 상태는 저장되거나 외부로 전송되지 않습니다.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.secondary),
          ),
        ],
      ),
    );
  }
}

class _ExamplePanel extends StatelessWidget {
  const _ExamplePanel({required this.borderColor, required this.child});

  final Color borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor.withValues(alpha: 0.65)),
      ),
      child: child,
    );
  }
}
