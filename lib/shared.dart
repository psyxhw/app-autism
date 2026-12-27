import 'package:flutter/material.dart';
import 'child.dart';
import 'data.dart';
import 'doctor.dart';
import 'main.dart';
import 'parent.dart';
import 'pin.dart';
import 'ui.dart';

Widget homeOf(Role? role) => switch (role) {
  Role.parent => const RoleShell(),
  Role.doctor => const RoleShell(),
  Role.child => const ChildPicker(),
  null => const StartScreen(),
};

/// The four tabs for a parent or a doctor.
class RoleShell extends StatefulWidget {
  const RoleShell({super.key});
  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final doctor = data.role == Role.doctor;
    final titles = [doctor ? t('My patients', 'Mes patients') : t('My children', 'Mes enfants'), 'Messages', t('Visits', 'Rendez-vous'), t('Profile', 'Profil')];
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        automaticallyImplyLeading: false,
        title: Text(titles[tab], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: brown)),
        actions: [
          TextButton.icon(onPressed: () { data.role = null; openOnly(context, const StartScreen()); }, icon: const Icon(Icons.swap_horiz), label: Text(t('Switch', 'Changer'))),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(listenable: data, builder: (_, _) => [
        doctor ? const DoctorHome() : const ParentHome(),
        const MessageList(),
        const VisitList(),
        const ProfileTab(),
      ][tab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFFFE7C4),
        indicatorColor: amber,
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(icon: Icon(doctor ? Icons.groups : Icons.home), label: doctor ? 'Patients' : t('Home', 'Accueil')),
          const NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          NavigationDestination(icon: const Icon(Icons.event), label: t('Visits', 'Visites')),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: t('Profile', 'Profil')),
        ],
      ),
    );
  }
}

class MessageList extends StatelessWidget {
  const MessageList({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: data.children.map((c) => Tile(
      Icons.chat_bubble_outline,
      data.role == Role.doctor ? t('Parent of ${c.fullName}', 'Parent de ${c.fullName}') : t('Doctor, about ${c.fullName}', 'Médecin, pour ${c.fullName}'),
      note: c.chat.isEmpty ? t('No messages yet', 'Aucun message') : c.chat.last.text,
      onTap: () => open(context, ChatScreen(child: c)),
    )).toList(),
  );
}

class ChatScreen extends StatefulWidget {
  final Child child;
  const ChatScreen({super.key, required this.child});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final text = TextEditingController();

  void send() {
    if (text.text.trim().isEmpty) return;
    data.change(() => widget.child.chat.add(Message(text.text.trim(), data.role!)));
    text.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(backgroundColor: cream, title: Text(data.role == Role.doctor ? t('Parent of ${widget.child.fullName}', 'Parent de ${widget.child.fullName}') : t('Doctor', 'Médecin'), style: const TextStyle(fontWeight: FontWeight.bold))),
    body: SafeArea(
      child: Column(children: [
        Expanded(
          child: ListenableBuilder(listenable: data, builder: (_, _) => ListView(
            reverse: true,
            padding: const EdgeInsets.all(20),
            children: widget.child.chat.reversed.map((m) => Align(
              alignment: m.from == data.role ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                constraints: const BoxConstraints(maxWidth: 280),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: m.from == data.role ? const Color(0xFFFFDDA6) : Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Text(m.text, style: const TextStyle(fontSize: 16)),
              ),
            )).toList(),
          )),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 12, 16),
          child: Row(children: [
            Expanded(child: TextField(
              controller: text,
              onSubmitted: (_) => send(),
              decoration: InputDecoration(hintText: t('Write a message', 'Écrire un message'), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none)),
            )),
            IconButton(tooltip: t('Send', 'Envoyer'), icon: const Icon(Icons.send, color: orange), onPressed: send),
          ]),
        ),
      ]),
    ),
  );
}

/// Parents ask for a visit, the doctor confirms it.
class VisitList extends StatelessWidget {
  const VisitList({super.key});
  @override
  Widget build(BuildContext context) {
    final doctor = data.role == Role.doctor;
    return ListView(padding: const EdgeInsets.all(20), children: [
      if (data.visits.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(t('No visits planned.', 'Aucun rendez-vous.'))),
      ...data.visits.map((v) => Tile(
        v.confirmed ? Icons.event_available : Icons.schedule,
        v.child.fullName,
        note: '${when(v.at)}\n${v.confirmed ? t('Confirmed', 'Confirmé') : t('Waiting for the doctor', 'En attente du médecin')}',
        end: Row(mainAxisSize: MainAxisSize.min, children: [
          if (doctor && !v.confirmed) IconButton(tooltip: t('Confirm', 'Confirmer'), icon: const Icon(Icons.check_circle, color: Colors.green, size: 32), onPressed: () => data.change(() => v.confirmed = true)),
          IconButton(tooltip: t('Cancel', 'Annuler'), icon: const Icon(Icons.cancel_outlined, color: Colors.red), onPressed: () => data.change(() => data.visits.remove(v))),
        ]),
      )),
      if (!doctor) ...[const SizedBox(height: 10), MainButton(t('Ask for a visit', 'Demander un rendez-vous'), () => open(context, const NewVisit()))],
    ]);
  }
}

class NewVisit extends StatefulWidget {
  const NewVisit({super.key});
  @override
  State<NewVisit> createState() => _NewVisitState();
}

class _NewVisitState extends State<NewVisit> {
  Child child = data.children.first;
  int day = 1, hour = 9;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    DateTime at(int d) => DateTime(now.year, now.month, now.day + d, hour);
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(backgroundColor: cream, title: Text(t('Ask for a visit', 'Demander un rendez-vous'))),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Heading(t('Child', 'Enfant')),
        Wrap(spacing: 8, runSpacing: 8, children: data.children.map((c) => ChoiceChip(label: Text(c.fullName), selected: c == child, onSelected: (_) => setState(() => child = c))).toList()),
        Heading(t('Day', 'Jour')),
        Wrap(spacing: 8, runSpacing: 8, children: [for (var d = 1; d <= 7; d++) ChoiceChip(label: Text('${two(at(d).day)}/${two(at(d).month)}'), selected: d == day, onSelected: (_) => setState(() => day = d))]),
        Heading(t('Time', 'Heure')),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final h in [9, 10, 11, 14, 15, 16]) ChoiceChip(label: Text('$h:00'), selected: h == hour, onSelected: (_) => setState(() => hour = h))]),
        const SizedBox(height: 32),
        MainButton(t('Send the request', 'Envoyer la demande'), () {
          data.change(() => data.visits.add(Visit(child, at(day))));
          Navigator.pop(context);
        }),
      ]),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Tile(Icons.account_circle, data.userName, note: '${data.role == Role.doctor ? t('Doctor', 'Médecin') : 'Parent'}\n${data.userEmail}'),
    Heading(t('Language', 'Langue')),
    Wrap(spacing: 8, children: [
      ChoiceChip(label: const Text('English'), selected: languageManager.value == 'en', onSelected: (_) => languageManager.value = 'en'),
      ChoiceChip(label: const Text('Français'), selected: languageManager.value == 'fr', onSelected: (_) => languageManager.value = 'fr'),
    ]),
    if (data.role == Role.parent) ...[
      Heading(t('Child lock', 'Verrou enfant')),
      Tile(Icons.lock_outline, t('Change the PIN', 'Changer le code PIN'), note: t('Asked before leaving the child’s side', 'Demandé pour quitter l’espace enfant'), onTap: () => changePin(context)),
    ],
    Heading(t('Privacy', 'Confidentialité')),
    Text(t('This is a demo with sample children. Nothing you type is saved or sent.', 'Ceci est une démo avec des enfants fictifs. Rien n’est enregistré ni envoyé.')),
    const SizedBox(height: 28),
    Tile(Icons.logout, t('Log out', 'Se déconnecter'), color: Colors.red, onTap: () { data.role = null; openOnly(context, const WelcomeBackScreen()); }),
  ]);
}
