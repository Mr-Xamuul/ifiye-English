import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../core/utils/a2_review_diagnostics.dart';
import '../../models/content/content_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_widgets.dart';

class UnitQuizScreen extends StatefulWidget {
  const UnitQuizScreen({required this.unit, super.key});
  final CourseUnit unit;

  @override
  State<UnitQuizScreen> createState() => _UnitQuizScreenState();
}

class _UnitQuizScreenState extends State<UnitQuizScreen> {
  int index = 0;
  int correct = 0;
  String? selected;
  bool finished = false;
  final Set<String> correctQuestionIds = {};

  bool get _isFinalReview => widget.unit.id.endsWith('-final-review');

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: 4,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isFinalReview
                ? '${widget.unit.levelId} · FINAL REVIEW'
                : '${widget.unit.levelId} · UNIT ${widget.unit.unitNumber}',
            style: const TextStyle(
              color: AppTheme.secondary,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
            ),
          ),
          const Text('QUIZ PROTOCOL'),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: .1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.primary.withValues(alpha: .35),
                ),
              ),
              child: Text(
                finished
                    ? 'DONE'
                    : '${index + 1}/${widget.unit.unitQuiz.length}',
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    body: CyberBackground(
      child: SafeArea(
        child: finished ? _result(context) : _cyberQuestion(context),
      ),
    ),
  );

  Widget _cyberQuestion(BuildContext context) {
    final item = widget.unit.unitQuiz[index];
    final progress = (index + 1) / widget.unit.unitQuiz.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                "Su'aal ${index + 1} / ${widget.unit.unitQuiz.length}",
                style: const TextStyle(
                  color: AppTheme.secondary,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: Color(0xFF7E8AA5),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(minHeight: 5, value: progress),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 14),
              children: [
                _HudQuestionPanel(
                  number: index + 1,
                  child: Text(
                    item.question,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFFF5F8FF),
                      fontWeight: FontWeight.w900,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (item.options.isEmpty)
                  TextField(
                    enabled: selected == null,
                    decoration: const InputDecoration(
                      hintText: 'Halkan ku qor jawaabta',
                      prefixIcon: Icon(Icons.keyboard_alt_outlined),
                    ),
                    onChanged: (value) => setState(
                      () =>
                          selected = value.trim().isEmpty ? null : value.trim(),
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: item.options.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.85,
                    ),
                    itemBuilder: (context, optionIndex) {
                      final option = item.options[optionIndex];
                      return _cyberAnswerButton(item, option, optionIndex);
                    },
                  ),
                if (selected != null) ...[
                  const SizedBox(height: 16),
                  _cyberFeedback(item),
                ],
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: selected == null ? null : _next,
            style: FilledButton.styleFrom(
              shadowColor: AppTheme.primary.withValues(alpha: .5),
              elevation: selected == null ? 0 : 6,
            ),
            icon: Icon(
              index == widget.unit.unitQuiz.length - 1
                  ? Icons.flag_rounded
                  : Icons.arrow_forward_rounded,
            ),
            label: Text(
              index == widget.unit.unitQuiz.length - 1
                  ? 'Dhammaystir quiz-ka'
                  : "Su'aasha xigta",
            ),
          ),
        ],
      ),
    );
  }

  Widget _cyberAnswerButton(
    PracticeExercise item,
    String option,
    int optionIndex,
  ) {
    final stateColor = _answerColor(item, option);
    final borderColor = stateColor ?? AppTheme.secondary;
    final textColor = stateColor ?? const Color(0xFFE7EDFA);

    return _HudOptionButton(
      accent: borderColor,
      selected: selected == option,
      revealed: selected != null,
      onPressed: selected == null ? () => _select(item, option) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: borderColor.withValues(alpha: .13),
              shape: BoxShape.circle,
              border: Border.all(color: borderColor.withValues(alpha: .7)),
            ),
            child: Text(
              String.fromCharCode(65 + optionIndex),
              style: TextStyle(
                color: borderColor,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              option,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cyberFeedback(PracticeExercise item) {
    final isCorrect = _isCorrect(item);
    final color = isCorrect ? AppTheme.primary : const Color(0xFFFF5577);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: .45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${isCorrect ? 'Sax!' : 'Khalad.'} ${item.explanationSomali}',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color? _answerColor(PracticeExercise item, String option) {
    if (selected == null) return null;
    if (option == item.correctAnswer) return AppTheme.primary;
    if (option == selected) return const Color(0xFFFF5577);
    return null;
  }

  bool _isCorrect(PracticeExercise item) =>
      selected?.toLowerCase() == item.correctAnswer.toLowerCase();

  void _select(PracticeExercise item, String answer) {
    setState(() {
      selected = answer;
      if (_isCorrect(item)) {
        correct++;
        correctQuestionIds.add(item.id);
      }
    });
  }

  void _next() {
    final item = widget.unit.unitQuiz[index];
    if (item.options.isEmpty && _isCorrect(item)) {
      correct++;
      correctQuestionIds.add(item.id);
    }
    if (index < widget.unit.unitQuiz.length - 1) {
      setState(() {
        index++;
        selected = null;
      });
      return;
    }
    final score = (correct / widget.unit.unitQuiz.length * 100).round();
    if (_isFinalReview) {
      context.read<AppProvider>().completeLevelFinalReview(
        widget.unit.levelId,
        score,
      );
    } else {
      context.read<AppProvider>().recordUnitQuizScore(widget.unit.id, score);
    }
    setState(() => finished = true);
  }

  Widget _result(BuildContext context) {
    final score = (correct / widget.unit.unitQuiz.length * 100).round();
    final passed = _isFinalReview || score >= 70;
    final diagnostics = widget.unit.id == 'a2-final-review'
        ? A2ReviewDiagnostics.calculate(
            widget.unit.unitQuiz,
            correctQuestionIds,
          )
        : null;
    return ListView(
      padding: const EdgeInsets.all(28),
      children: [
        Icon(
          passed ? Icons.emoji_events : Icons.refresh,
          size: 100,
          color: passed ? Colors.amber : Theme.of(context).colorScheme.primary,
        ),
        Text(
          _isFinalReview
              ? 'Final Review waa la dhammaystiray!'
              : passed
              ? 'Hambalyo, waad gudubtay!'
              : 'Weli maadan gudbin',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        Text(
          '$score%',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            children: [
              ListTile(
                title: const Text('Jawaabaha saxda ah'),
                trailing: Text('$correct'),
              ),
              ListTile(
                title: const Text('Jawaabaha khaldan'),
                trailing: Text('${widget.unit.unitQuiz.length - correct}'),
              ),
              ListTile(
                title: const Text('Passing score'),
                trailing: const Text('70%'),
              ),
              Text(
                _isFinalReview
                    ? score >= 70
                          ? 'Waxaad diyaar u tahay ${widget.unit.levelId} Final Exam. Final Exam indicator-ku hadda waa furmay.'
                          : 'Review-ga waad dhammaystirtay, laakiin score-ku wuxuu ka hooseeyaa 70%. Dib u eeg topics-ka aad ku liidato ka hor Final Exam.'
                    : passed
                    ? widget.unit.id == 'a1-u10'
                          ? 'A1 Final Review hadda waa kuu furmay. Final Exam weli waa locked.'
                          : 'Unit ${widget.unit.unitNumber + 1} hadda waa kuu furmay.'
                    : widget.unit.id == 'a1-u10'
                    ? 'Dib u eeg conversation starters/endings, personal information, school/work, shopping/restaurant, help, phone, plans iyo best responses; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u09'
                    ? 'Dib u eeg places vocabulary, jid weydiinta, left/right/straight, imperatives, location prepositions, can/cannot, gaadiidka iyo textual maps; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u08'
                    ? 'Dib u eeg home/room vocabulary, household objects, there is/there are, prepositions, where questions iyo this/that/these/those; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u07'
                    ? 'Dib u eeg food/drink vocabulary, likes, dalbashada, countable/uncountable, a/an/some, some/any, much/many iyo menu reading; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u06'
                    ? 'Dib u eeg saacadda, past/to, half/quarter, maalmaha, bilaha, taariikhaha, at/on/in iyo jadwallada; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u05'
                    ? 'Dib u eeg daily activities, Present Simple positive/negative/questions, do/does, third-person forms iyo frequency words; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u04'
                    ? 'Dib u eeg family vocabulary, have/has, possessive adjectives, muuqaalka, dabeecadda iyo this/that/these/those; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u03'
                    ? 'Dib u eeg tirooyinka, da’da, telefoonka, cinwaannada, qiimaha, taariikhaha iyo foomamka; kadib mar kale isku day.'
                    : widget.unit.id == 'a1-u02'
                    ? 'Dib u eeg Basic Greetings, am/is/are, formal iyo informal greetings, iyo wada sheekeysiyada; kadib mar kale isku day.'
                    : 'Dib u eeg casharrada, kadib mar kale isku day.',
                style: TextStyle(
                  color: passed ? Colors.green : Colors.deepOrange,
                ),
              ),
            ],
          ),
        ),
        if (diagnostics != null) ...[
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diagnostics.readinessLabel,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Grammar ${diagnostics.categoryScores['grammar'] ?? 0}% • '
                  'Vocabulary ${diagnostics.categoryScores['vocabulary'] ?? 0}% • '
                  'Reading ${diagnostics.categoryScores['reading'] ?? 0}% • '
                  'Communication ${diagnostics.categoryScores['communication'] ?? 0}% • '
                  'Notices/forms ${diagnostics.categoryScores['documents'] ?? 0}%',
                ),
                const SizedBox(height: 8),
                Text(
                  'Meelaha ugu fiican: ${diagnostics.strongestAreas.join(', ')}',
                ),
                Text(
                  'Meelaha tabarta yar: ${diagnostics.weakestAreas.join(', ')}',
                ),
                Text(
                  diagnostics.recommendedSectionIds.isEmpty
                      ? 'Review Weak Areas: talo gaar ah looma baahna.'
                      : 'Review Weak Areas: ${diagnostics.recommendedSectionIds.join(', ')}',
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(onPressed: _retry, child: const Text('Mar kale qaado')),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Ku noqo Unit ${widget.unit.unitNumber}'),
        ),
      ],
    );
  }

  void _retry() => setState(() {
    index = 0;
    correct = 0;
    selected = null;
    finished = false;
    correctQuestionIds.clear();
  });
}

class _HudQuestionPanel extends StatelessWidget {
  const _HudQuestionPanel({required this.number, required this.child});

  final int number;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _HudPanelPainter(),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 178),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(27, 26, 27, 38),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  color: AppTheme.secondary,
                  size: 17,
                ),
                const SizedBox(width: 7),
                Text(
                  'QUESTION // ${number.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.35,
                  ),
                ),
                const Spacer(),
                ...List.generate(
                  3,
                  (i) => Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 4),
                    color: i == 0
                        ? AppTheme.accent
                        : AppTheme.secondary.withValues(alpha: .35),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 23),
            child,
          ],
        ),
      ),
    ),
  );
}

class _HudOptionButton extends StatelessWidget {
  const _HudOptionButton({
    required this.accent,
    required this.selected,
    required this.revealed,
    required this.onPressed,
    required this.child,
  });

  final Color accent;
  final bool selected;
  final bool revealed;
  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: selected ? .97 : 1,
    duration: const Duration(milliseconds: 160),
    child: CustomPaint(
      painter: _HudOptionPainter(
        accent: accent,
        active: selected,
        revealed: revealed,
      ),
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.fromLTRB(16, 19, 16, 15),
          backgroundColor: Colors.transparent,
          foregroundColor: const Color(0xFFE7EDFA),
          disabledForegroundColor: const Color(0xFFE7EDFA),
          side: BorderSide.none,
          shape: const RoundedRectangleBorder(),
        ),
        onPressed: onPressed,
        child: child,
      ),
    ),
  );
}

class _HudPanelPainter extends CustomPainter {
  const _HudPanelPainter();

  Path _path(Size size) => Path()
    ..moveTo(22, 3)
    ..lineTo(size.width * .28, 3)
    ..lineTo(size.width * .33, 10)
    ..lineTo(size.width * .67, 10)
    ..lineTo(size.width * .72, 3)
    ..lineTo(size.width - 25, 3)
    ..lineTo(size.width - 4, 23)
    ..lineTo(size.width - 4, size.height - 32)
    ..lineTo(size.width - 20, size.height - 15)
    ..lineTo(size.width * .68, size.height - 15)
    ..lineTo(size.width * .63, size.height - 4)
    ..lineTo(size.width * .37, size.height - 4)
    ..lineTo(size.width * .32, size.height - 15)
    ..lineTo(20, size.height - 15)
    ..lineTo(4, size.height - 32)
    ..lineTo(4, 23)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);
    final rect = Offset.zero & size;
    canvas.drawShadow(
      path,
      AppTheme.secondary.withValues(alpha: .35),
      16,
      true,
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10195B), Color(0xFF07192D), Color(0xFF06324A)],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0xFF4435D2).withValues(alpha: .88),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = const LinearGradient(
          colors: [Color(0xFF5740FF), AppTheme.secondary],
        ).createShader(rect),
    );
    final cyan = Paint()
      ..color = AppTheme.secondary
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(size.width * .34, 8),
      Offset(size.width * .43, 8),
      cyan,
    );
    canvas.drawLine(
      Offset(size.width * .67, 8),
      Offset(size.width * .76, 8),
      cyan,
    );
    final detail = Paint()..color = AppTheme.secondary.withValues(alpha: .5);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(
        Rect.fromLTWH(23 + (i * 10), size.height - 28, 6, 6),
        detail,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HudOptionPainter extends CustomPainter {
  const _HudOptionPainter({
    required this.accent,
    required this.active,
    required this.revealed,
  });

  final Color accent;
  final bool active;
  final bool revealed;

  Path _path(Size size) => Path()
    ..moveTo(14, 3)
    ..lineTo(size.width * .35, 3)
    ..lineTo(size.width * .41, 9)
    ..lineTo(size.width * .69, 9)
    ..lineTo(size.width * .75, 3)
    ..lineTo(size.width - 15, 3)
    ..lineTo(size.width - 3, 15)
    ..lineTo(size.width - 3, size.height - 15)
    ..lineTo(size.width - 15, size.height - 3)
    ..lineTo(14, size.height - 3)
    ..lineTo(3, size.height - 14)
    ..lineTo(3, 14)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _path(size);
    final rect = Offset.zero & size;
    if (active) {
      canvas.drawShadow(path, accent.withValues(alpha: .55), 11, true);
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          colors: [
            const Color(0xFF15124B),
            active ? accent.withValues(alpha: .2) : const Color(0xFF06324A),
          ],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 3 : 2
        ..shader = LinearGradient(
          colors: [const Color(0xFF5540DC), accent],
        ).createShader(rect),
    );
    final notch = Paint()
      ..color = accent
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(size.width * .41, 8),
      Offset(size.width * .52, 8),
      notch,
    );
    final detail = Paint()
      ..color = accent.withValues(alpha: revealed ? .8 : .4);
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(
        Rect.fromLTWH(size.width - 35 + (i * 7), size.height - 13, 4, 4),
        detail,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HudOptionPainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.active != active ||
      oldDelegate.revealed != revealed;
}

class CyberBackground extends StatelessWidget {
  const CyberBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: AppTheme.background),
      Positioned(
        top: -140,
        right: -100,
        child: Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppTheme.secondary.withValues(alpha: .12),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      Positioned(
        bottom: -180,
        left: -120,
        child: Container(
          width: 360,
          height: 360,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppTheme.accent.withValues(alpha: .08),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
      const CustomPaint(painter: _CyberGridPainter()),
      child,
    ],
  );
}

class _CyberGridPainter extends CustomPainter {
  const _CyberGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.secondary.withValues(alpha: .025)
      ..strokeWidth = 1;
    const gap = 34.0;
    for (double x = 0; x <= size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
