import 'package:flutter/material.dart';
import 'data.dart';

const cream = Color(0xFFF9F3E7);
const orange = Color(0xFFF28C00);
const amber = Color(0xFFF7B045);
const brown = Color(0xFF4A3428);

void open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));
void openOnly(BuildContext context, Widget page) => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => page), (_) => false);
void say(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));

class Heading extends StatelessWidget {
  final String text;
  const Heading(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 10),
    child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: brown)),
  );
}

/// The white rounded row used all over the app.
class Tile extends StatelessWidget {
  final IconData icon;
  final String title, note;
  final VoidCallback? onTap;
  final Widget? end;
  final Color color;
  const Tile(this.icon, this.title, {this.note = '', this.onTap, this.end, this.color = orange, super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              if (note.isNotEmpty) Text(note, style: const TextStyle(fontSize: 14, color: Color(0xFF6B5B50))),
            ])),
            if (end != null) end! else if (onTap != null) const Icon(Icons.chevron_right, color: orange),
          ]),
        ),
      ),
    ),
  );
}

class MainButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  const MainButton(this.text, this.onPressed, {super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(backgroundColor: amber, foregroundColor: brown, elevation: 0, textStyle: const TextStyle(fontFamily: 'Roboto', fontSize: 17, fontWeight: FontWeight.bold), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
      child: Text(text),
    ),
  );
}

/// How often the child picked each feeling.
class FeelingBars extends StatelessWidget {
  final Child child;
  const FeelingBars(this.child, {super.key});
  @override
  Widget build(BuildContext context) {
    final counts = {for (final f in feelings) f: child.answers.where((a) => a.choice == f).length};
    final top = counts.values.fold(1, (a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: counts.entries.map((e) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Icon(e.key.icon, color: child.color, size: 24),
          const SizedBox(width: 10),
          SizedBox(width: 96, child: Text(e.key.label)),
          Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(6), child: LinearProgressIndicator(value: e.value / top, minHeight: 12, color: child.color, backgroundColor: cream))),
          SizedBox(width: 26, child: Text('${e.value}', textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.bold))),
        ]),
      )).toList()),
    );
  }
}

/// Asks for one of the day steps and adds it to the child's day.
void addDayStep(BuildContext context, Child child) => showModalBottomSheet(
  context: context,
  backgroundColor: cream,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Heading(t('Add a step to the day', 'Ajouter une étape')),
        Wrap(spacing: 8, runSpacing: 8, children: daySteps.where((s) => child.day.every((d) => d.what != s)).map((s) => ActionChip(
          avatar: Icon(s.icon, color: orange),
          label: Text(s.label),
          onPressed: () {
            data.change(() => child.day.add(DayStep(s)));
            Navigator.pop(sheet);
          },
        )).toList()),
      ]),
    ),
  ),
);
