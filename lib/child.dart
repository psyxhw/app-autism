import 'dart:math';
import 'package:flutter/material.dart';
import 'data.dart';
import 'main.dart';
import 'pin.dart';
import 'ui.dart';

/// Opened from the start screen: who is using the phone?
class ChildPicker extends StatelessWidget {
  const ChildPicker({super.key});
  @override
  Widget build(BuildContext context) => ParentLock(
    onUnlock: () { data.role = null; openOnly(context, const StartScreen()); },
    child: Scaffold(
    backgroundColor: cream,
    appBar: AppBar(backgroundColor: cream, automaticallyImplyLeading: false, actions: const [ParentButton(color: brown)]),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
      Text(t('Who are you?', 'Qui es-tu ?'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: brown)),
      const SizedBox(height: 24),
      ...data.children.map((c) => _Big(icon: Icons.child_care, text: c.fullName, color: c.color, onTap: () => open(context, ChildHome(child: c)))),
    ]))),
  ));
}

class _Big extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback onTap;
  const _Big({required this.icon, required this.text, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(20), child: Row(children: [
          Icon(icon, size: 56, color: color),
          const SizedBox(width: 20),
          Expanded(child: Text(text, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color))),
        ])),
      ),
    ),
  );
}

/// Coloured page with large white text, used by every screen of the child's side.
class _ChildPage extends StatelessWidget {
  final Child child;
  final String title;
  final List<Widget> children;
  final bool locked;
  const _ChildPage({required this.child, required this.title, required this.children, this.locked = false});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: child.color,
    appBar: AppBar(backgroundColor: child.color, foregroundColor: Colors.white, automaticallyImplyLeading: !locked, actions: [
      if (locked) const ParentButton(color: Colors.white),
      const Icon(Icons.star_rounded, color: Color(0xFFFFE082), size: 30),
      Padding(padding: const EdgeInsets.only(right: 20, left: 4), child: ListenableBuilder(listenable: data, builder: (_, _) => Text('${child.stars}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)))),
    ]),
    body: ListView(padding: const EdgeInsets.fromLTRB(24, 4, 24, 28), children: [
      Text(title, style: const TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.bold, color: Colors.white)),
      const SizedBox(height: 20),
      ...children,
    ]),
  );
}

class ChildHome extends StatelessWidget {
  final Child child;
  /// Set when a parent handed over the phone: going back then needs the PIN.
  final bool locked;
  const ChildHome({super.key, required this.child, this.locked = false});
  @override
  Widget build(BuildContext context) {
    Widget go(IconData icon, String text, Widget page) => _Big(icon: icon, text: text, color: child.color, onTap: () => open(context, page));
    final page = _ChildPage(child: child, locked: locked, title: t('Hello ${child.fullName}', 'Bonjour ${child.fullName}'), children: [
      go(Icons.sentiment_very_satisfied, t('How I feel', 'Ce que je ressens'), CardScreen(child: child, question: 'How do you feel?', questionFr: 'Comment te sens-tu ?', start: 'I feel:', startFr: 'Je me sens :', choices: feelings)),
      go(Icons.back_hand, t('I want', 'Je veux'), CardScreen(child: child, question: 'What do you want?', questionFr: 'Que veux-tu ?', start: 'I want:', startFr: 'Je veux :', choices: wishes)),
      go(Icons.checklist, t('My day', 'Ma journée'), DayScreen(child: child)),
      go(Icons.extension, t('Play', 'Jouer'), MatchGame(child: child)),
      go(Icons.air, t('Calm down', 'Se calmer'), CalmScreen(child: child)),
    ]);
    return locked ? ParentLock(onUnlock: () => Navigator.pop(context), child: page) : page;
  }
}

/// Picture cards. The choice is shown very large, and the parent and doctor can see it.
class CardScreen extends StatelessWidget {
  final Child child;
  final String question, questionFr, start, startFr;
  final List<Choice> choices;
  const CardScreen({super.key, required this.child, required this.question, required this.questionFr, required this.start, required this.startFr, required this.choices});
  @override
  Widget build(BuildContext context) => _ChildPage(child: child, title: t(question, questionFr), children: [
    GridView.count(
      crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      children: choices.map((c) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            data.change(() => child.answers.insert(0, Answer(question, c)));
            open(context, _ChildPage(child: child, title: t(start, startFr), children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(32)),
                child: Column(children: [
                  Icon(c.icon, size: 150, color: child.color),
                  Text(c.label, textAlign: TextAlign.center, style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: child.color)),
                ]),
              ),
              const SizedBox(height: 20),
              Text(t('Show it to your parent.', 'Montre-le à ton parent.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, color: Colors.white)),
            ]));
          },
          child: Padding(padding: const EdgeInsets.all(10), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(child: FittedBox(child: Icon(c.icon, size: 64, color: child.color))),
            const SizedBox(height: 6),
            Text(c.label, textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.15, fontWeight: FontWeight.bold, color: child.color)),
          ])),
        ),
      )).toList(),
    ),
  ]);
}

class DayScreen extends StatelessWidget {
  final Child child;
  const DayScreen({super.key, required this.child});
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: data, builder: (_, _) => _ChildPage(child: child, title: t('My day', 'Ma journée'), children: [
    if (child.day.isEmpty) Text(t('Nothing planned yet.', 'Rien de prévu.'), style: const TextStyle(fontSize: 20, color: Colors.white)),
    ...child.day.map((s) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: s.done ? const Color(0xFFDFF3DC) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => data.change(() { s.done = !s.done; child.stars += s.done ? 1 : -1; }),
          child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
            Icon(s.what.icon, size: 44, color: child.color),
            const SizedBox(width: 16),
            Expanded(child: Text(s.what.label, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold))),
            Icon(s.done ? Icons.check_circle : Icons.circle_outlined, size: 38, color: s.done ? Colors.green : Colors.grey),
          ])),
        ),
      ),
    )),
  ]));
}

/// Find the same picture, five rounds, one star at the end.
class MatchGame extends StatefulWidget {
  final Child child;
  const MatchGame({super.key, required this.child});
  @override
  State<MatchGame> createState() => _MatchGameState();
}

class _MatchGameState extends State<MatchGame> {
  static const pictures = [Icons.pets, Icons.directions_car, Icons.star, Icons.local_florist, Icons.sailing, Icons.icecream, Icons.sports_soccer, Icons.umbrella];
  static const rounds = 5;
  final random = Random();
  int round = 0;
  bool wrong = false;
  late List<IconData> options;
  late IconData target;

  @override
  void initState() { super.initState(); deal(); }

  void deal() {
    options = ([...pictures]..shuffle(random)).take(4).toList();
    target = options[random.nextInt(4)];
    wrong = false;
  }

  void pick(IconData icon) => setState(() {
    if (icon != target) { wrong = true; return; }
    round++;
    if (round == rounds) { data.change(() => widget.child.stars++); } else { deal(); }
  });

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (round == rounds) {
      return _ChildPage(child: child, title: t('Well done!', 'Bravo !'), children: [
        const Icon(Icons.star_rounded, size: 200, color: Color(0xFFFFE082)),
        const SizedBox(height: 20),
        MainButton(t('Play again', 'Rejouer'), () => setState(() { round = 0; deal(); })),
      ]);
    }
    return _ChildPage(child: child, title: wrong ? t('Try again', 'Essaie encore') : t('Find the same', 'Trouve le même'), children: [
      Icon(target, size: 130, color: Colors.white),
      const SizedBox(height: 20),
      GridView.count(
        crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 1.25, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        children: options.map((o) => Material(
          color: Colors.white, borderRadius: BorderRadius.circular(24),
          child: InkWell(borderRadius: BorderRadius.circular(24), onTap: () => pick(o), child: Icon(o, size: 70, color: child.color)),
        )).toList(),
      ),
      const SizedBox(height: 20),
      LinearProgressIndicator(value: round / rounds, minHeight: 10, borderRadius: BorderRadius.circular(6), color: const Color(0xFFFFE082), backgroundColor: Colors.white24),
    ]);
  }
}

/// A slow circle to breathe with.
class CalmScreen extends StatefulWidget {
  final Child child;
  const CalmScreen({super.key, required this.child});
  @override
  State<CalmScreen> createState() => _CalmScreenState();
}

class _CalmScreenState extends State<CalmScreen> with SingleTickerProviderStateMixin {
  late final breath = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  @override
  void dispose() { breath.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => _ChildPage(child: widget.child, title: t('Breathe with the circle', 'Respire avec le cercle'), children: [
    SizedBox(height: 380, child: AnimatedBuilder(animation: breath, builder: (_, _) {
      final size = 150 + 140 * Curves.easeInOut.transform(breath.value);
      return Center(child: Container(
        width: size, height: size, alignment: Alignment.center,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: Text(breath.status == AnimationStatus.forward ? t('In', 'Inspire') : t('Out', 'Souffle'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: widget.child.color)),
      ));
    })),
  ]);
}
