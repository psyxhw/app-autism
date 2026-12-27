import 'package:flutter/material.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart' as picker;
import 'child.dart';
import 'data.dart';
import 'shared.dart';
import 'ui.dart';

class ParentHome extends StatelessWidget {
  const ParentHome({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    ...data.children.map((c) => Tile(
      Icons.child_care, c.fullName, color: c.color,
      note: c.answers.isEmpty ? '${c.genderLabel}, ${c.dateOfBirth}' : '${t('Last answer', 'Dernière réponse')} : ${c.answers.first.choice.label}',
      onTap: () => open(context, ChildDetails(child: c)),
    )),
    Tile(Icons.add_circle_outline, t('Add child', 'Ajouter un enfant'), onTap: () => open(context, const AddChildScreen())),
  ]);
}

/// One child, as the parent sees it.
class ChildDetails extends StatelessWidget {
  final Child child;
  const ChildDetails({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(backgroundColor: cream, title: Text(child.fullName, style: const TextStyle(fontWeight: FontWeight.bold))),
    body: ListenableBuilder(listenable: data, builder: (_, _) => ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 28), children: [
      MainButton(t('Give the phone to ${child.fullName}', 'Passer le téléphone à ${child.fullName}'), () => open(context, ChildHome(child: child, locked: true))),
      Heading(t('Feelings', 'Émotions')),
      FeelingBars(child),
      Heading(t('Latest answers', 'Dernières réponses')),
      if (child.answers.isEmpty) Text(t('Nothing yet.', 'Rien pour le moment.')),
      ...child.answers.take(4).map((a) => Tile(a.choice.icon, a.choice.label, note: when(a.at), color: child.color)),
      Heading(t('Today', 'Aujourd’hui')),
      ...child.day.map((s) => Tile(s.what.icon, s.what.label, color: child.color, end: Row(mainAxisSize: MainAxisSize.min, children: [
        if (s.done) const Icon(Icons.check_circle, color: Colors.green),
        IconButton(tooltip: t('Remove', 'Retirer'), icon: const Icon(Icons.close), onPressed: () => data.change(() => child.day.remove(s))),
      ]))),
      Tile(Icons.add_circle_outline, t('Add a step', 'Ajouter une étape'), onTap: () => addDayStep(context, child)),
      Heading(t('Advice from the doctor', 'Conseils du médecin')),
      if (child.advice.isEmpty) Text(t('Nothing yet.', 'Rien pour le moment.')),
      ...child.advice.map((a) => Tile(Icons.lightbulb_outline, a)),
      const SizedBox(height: 10),
      MainButton(t('Write to the doctor', 'Écrire au médecin'), () => open(context, ChatScreen(child: child))),
    ])),
  );
}

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({super.key});
  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final name = TextEditingController();
  String birth = '';
  String gender = 'Male';

  void pickDate() => picker.DatePicker.showDatePicker(
    context,
    minTime: DateTime(2010),
    maxTime: DateTime.now(),
    currentTime: DateTime(2020),
    locale: languageManager.value == 'fr' ? picker.LocaleType.fr : picker.LocaleType.en,
    onConfirm: (d) => setState(() => birth = '${two(d.day)}/${two(d.month)}/${d.year}'),
    theme: const picker.DatePickerTheme(headerColor: cream, itemStyle: TextStyle(color: brown, fontWeight: FontWeight.bold, fontSize: 18), doneStyle: TextStyle(color: orange, fontSize: 16, fontWeight: FontWeight.bold)),
  );

  void add() {
    if (name.text.trim().isEmpty || birth.isEmpty) return say(context, t('Please fill all information', 'Veuillez tout remplir'));
    data.change(() => data.children.add(Child(fullName: name.text.trim(), dateOfBirth: birth, gender: gender)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(backgroundColor: cream, title: Text(t('Adding a child', 'Ajouter un enfant'), style: const TextStyle(fontWeight: FontWeight.bold))),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      TextField(controller: name, decoration: InputDecoration(hintText: t('First name', 'Prénom'), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none))),
      const SizedBox(height: 12),
      Tile(Icons.calendar_month, birth.isEmpty ? t('Date of birth', 'Date de naissance') : birth, onTap: pickDate),
      Heading(t('Gender', 'Sexe')),
      Wrap(spacing: 8, children: [
        ChoiceChip(label: Text(t('Boy', 'Garçon')), selected: gender == 'Male', onSelected: (_) => setState(() => gender = 'Male')),
        ChoiceChip(label: Text(t('Girl', 'Fille')), selected: gender == 'Female', onSelected: (_) => setState(() => gender = 'Female')),
      ]),
      const SizedBox(height: 32),
      MainButton(t('Add', 'Ajouter'), add),
    ]),
  );
}
