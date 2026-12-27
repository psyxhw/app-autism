import 'package:flutter/material.dart';
import 'data.dart';
import 'shared.dart';
import 'ui.dart';

class DoctorHome extends StatelessWidget {
  const DoctorHome({super.key});
  @override
  Widget build(BuildContext context) {
    final waiting = data.visits.where((v) => !v.confirmed).toList();
    return ListView(padding: const EdgeInsets.all(20), children: [
      ...data.children.map((c) => Tile(
        Icons.child_care, c.fullName, color: c.color,
        note: c.answers.isEmpty ? '${c.genderLabel}, ${c.dateOfBirth}' : '${c.answers.first.choice.label}, ${when(c.answers.first.at)}',
        onTap: () => open(context, PatientScreen(child: c)),
      )),
      Heading(t('Visits to confirm', 'Rendez-vous à confirmer')),
      if (waiting.isEmpty) Text(t('Nothing waiting.', 'Rien en attente.')),
      ...waiting.map((v) => Tile(Icons.schedule, v.child.fullName, note: when(v.at), end: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: amber, foregroundColor: brown),
        onPressed: () => data.change(() => v.confirmed = true),
        child: Text(t('Confirm', 'Confirmer')),
      ))),
    ]);
  }
}

/// One child, as the doctor sees it.
class PatientScreen extends StatefulWidget {
  final Child child;
  const PatientScreen({super.key, required this.child});
  @override
  State<PatientScreen> createState() => _PatientScreenState();
}

class _PatientScreenState extends State<PatientScreen> {
  final advice = TextEditingController();
  Child get child => widget.child;

  void give() {
    if (advice.text.trim().isEmpty) return;
    data.change(() => child.advice.insert(0, advice.text.trim()));
    advice.clear();
    say(context, t('The parent can see it now', 'Le parent peut le voir'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(backgroundColor: cream, title: Text(child.fullName, style: const TextStyle(fontWeight: FontWeight.bold))),
    body: ListenableBuilder(listenable: data, builder: (_, _) => ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 28), children: [
      Text('${child.genderLabel}, ${t('born', 'né(e) le')} ${child.dateOfBirth}', style: const TextStyle(fontSize: 16)),
      Heading(t('Feelings', 'Émotions')),
      FeelingBars(child),
      Heading(t('Latest answers', 'Dernières réponses')),
      if (child.answers.isEmpty) Text(t('Nothing yet.', 'Rien pour le moment.')),
      ...child.answers.take(5).map((a) => Tile(a.choice.icon, a.choice.label, note: when(a.at), color: child.color)),
      Heading(t('Advice for the parent', 'Conseils au parent')),
      TextField(controller: advice, minLines: 2, maxLines: 4, decoration: InputDecoration(hintText: t('Write advice', 'Écrire un conseil'), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
      const SizedBox(height: 10),
      MainButton(t('Send advice', 'Envoyer le conseil'), give),
      const SizedBox(height: 10),
      ...child.advice.map((a) => Tile(Icons.lightbulb_outline, a, end: IconButton(tooltip: t('Remove', 'Retirer'), icon: const Icon(Icons.close), onPressed: () => data.change(() => child.advice.remove(a))))),
      Heading(t('The child’s day', 'La journée de l’enfant')),
      ...child.day.map((s) => Tile(s.what.icon, s.what.label, color: child.color, end: Icon(s.done ? Icons.check_circle : Icons.circle_outlined, color: s.done ? Colors.green : Colors.grey))),
      Tile(Icons.add_circle_outline, t('Suggest a step', 'Proposer une étape'), onTap: () => addDayStep(context, child)),
      const SizedBox(height: 10),
      MainButton(t('Write to the parent', 'Écrire au parent'), () => open(context, ChatScreen(child: child))),
    ])),
  );
}
