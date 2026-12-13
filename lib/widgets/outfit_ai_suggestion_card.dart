import 'package:flutter/material.dart';

import '../config.dart';
import '../models/clothing.dart';

/// 穿搭 AI 建议演示组件。
/// 当前使用预先准备的 Mock 文案，不连接真实 AI 服务。
class OutfitAiSuggestionCard extends StatefulWidget {
  const OutfitAiSuggestionCard({
    super.key,
    required this.top,
    required this.bottom,
    required this.shoes,
  });

  final Clothing? top;
  final Clothing? bottom;
  final Clothing? shoes;

  @override
  State<OutfitAiSuggestionCard> createState() => _OutfitAiSuggestionCardState();
}

class _OutfitAiSuggestionCardState extends State<OutfitAiSuggestionCard> {
  bool _isLoading = false;
  bool _hasSuggestion = false;
  int _requestId = 0;

  @override
  void didUpdateWidget(covariant OutfitAiSuggestionCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    final selectionChanged =
        oldWidget.top?.id != widget.top?.id ||
        oldWidget.bottom?.id != widget.bottom?.id ||
        oldWidget.shoes?.id != widget.shoes?.id;

    if (selectionChanged) {
      _requestId++;

      _isLoading = false;
      _hasSuggestion = false;
    }
  }

  Future<void> _analyzeOutfit() async {
    if (widget.top == null || widget.bottom == null || widget.shoes == null) {
      return;
    }

    final requestId = ++_requestId;

    setState(() {
      _isLoading = true;
      _hasSuggestion = false;
    });

    await Future.delayed(aiMockDelay);

    if (!mounted || requestId != _requestId) return;

    setState(() {
      _isLoading = false;
      _hasSuggestion = true;
    });
  }

  String _buildSuggestion() {
    final top = widget.top!;
    final bottom = widget.bottom!;
    final shoes = widget.shoes!;

    final topColor = top.color.trim().isEmpty ? '상의 색상' : top.color.trim();
    final bottomColor = bottom.color.trim().isEmpty
        ? '하의 색상'
        : bottom.color.trim();
    final shoeColor = shoes.color.trim().isEmpty ? '신발 색상' : shoes.color.trim();

    final allTags = [
      ...top.tags,
      ...bottom.tags,
      ...shoes.tags,
    ].where((tag) => tag.trim().isNotEmpty).toSet().toList();

    final tagText = allTags.isEmpty
        ? '선택한 아이템의 디자인과 색상을 중심으로'
        : allTags.take(3).join(', ');

    return '''
오늘의 추천 코디

상의: ${top.title}
하의: ${bottom.title}
신발: ${shoes.title}

색상 조합
$topColor, $bottomColor, $shoeColor의 조화를 중심으로 코디를 구성했어요.

스타일 포인트
$tagText 전체적인 균형을 맞추는 것이 좋아요.

코디 팁
액세서리는 너무 많이 추가하기보다 한두 가지로 포인트를 주면 더욱 깔끔한 스타일을 완성할 수 있어요.
''';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final canAnalyze =
        widget.top != null && widget.bottom != null && widget.shoes != null;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI 코디 추천',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '선택한 아이템을 바탕으로 코디 팁을 확인해 보세요.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'AI 생성 예시 · 실제 AI가 아니라 미리 준비한 답입니다',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: !canAnalyze || _isLoading ? null : _analyzeOutfit,
                icon: _isLoading
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.auto_awesome, size: 19),
                label: Text(_isLoading ? '코디 분석 중...' : 'AI 코디 분석하기'),
              ),
            ),

            if (!canAnalyze && !_hasSuggestion) ...[
              const SizedBox(height: 10),
              Text(
                '상의, 하의, 신발을 모두 선택하면 분석할 수 있어요.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.secondary),
              ),
            ],

            if (_hasSuggestion) ...[
              const SizedBox(height: 18),
              Divider(color: colors.outlineVariant),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: colors.primary,
                    size: 19,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '코디 추천 결과',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                _buildSuggestion(),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(height: 1.7),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
