import 'package:flutter/material.dart';

/// Everything the three sides of the app share. Kept in memory: closing the app clears it.
enum Role { parent, child, doctor }

class Message {
  final String text;
  final Role from;
  const Message(this.text, this.from);
}

class Answer {
  final String question;
  final Choice choice;
  final DateTime at;
  Answer(this.question, this.choice, [DateTime? at]) : at = at ?? DateTime.now();
}

class Choice {
  final IconData icon;
  final String en, fr;
  const Choice(this.icon, this.en, this.fr);
  String get label => t(en, fr);
}

class DayStep {
  final Choice what;
  bool done;
  DayStep(this.what, {this.done = false});
}

class Visit {
  final Child child;
  final DateTime at;
  bool confirmed;
  Visit(this.child, this.at, {this.confirmed = false});
}

class Child {
  final String fullName, dateOfBirth, gender;
  final List<Answer> answers = [];
  final List<DayStep> day = [];
  final List<String> advice = [];
  final List<Message> chat = [];
  int stars = 0;
  Child({required this.fullName, required this.dateOfBirth, required this.gender});

  Color get color => gender == 'Male' ? const Color(0xFF4C87D9) : const Color(0xFFD9499F);
  String get genderLabel => gender == 'Male' ? t('Boy', 'Garçon') : t('Girl', 'Fille');
}

const feelings = [
  Choice(Icons.sentiment_very_satisfied, 'Happy', 'Content'),
  Choice(Icons.sentiment_dissatisfied, 'Sad', 'Triste'),
  Choice(Icons.sentiment_very_dissatisfied, 'Angry', 'En colère'),
  Choice(Icons.bedtime, 'Tired', 'Fatigué'),
  Choice(Icons.healing, 'It hurts', 'J’ai mal'),
  Choice(Icons.volume_up, 'Too loud', 'Trop de bruit'),
];

const wishes = [
  Choice(Icons.water_drop, 'Water', 'De l’eau'),
  Choice(Icons.restaurant, 'Food', 'Manger'),
  Choice(Icons.toys, 'Play', 'Jouer'),
  Choice(Icons.park, 'Go outside', 'Sortir'),
  Choice(Icons.wc, 'Toilet', 'Toilettes'),
  Choice(Icons.favorite, 'A hug', 'Un câlin'),
];

const daySteps = [
  Choice(Icons.wb_sunny, 'Wake up', 'Se réveiller'),
  Choice(Icons.checkroom, 'Get dressed', 'S’habiller'),
  Choice(Icons.free_breakfast, 'Breakfast', 'Petit déjeuner'),
  Choice(Icons.clean_hands, 'Wash hands', 'Se laver les mains'),
  Choice(Icons.school, 'School', 'École'),
  Choice(Icons.toys, 'Play time', 'Jouer'),
  Choice(Icons.bathtub, 'Bath', 'Bain'),
  Choice(Icons.menu_book, 'Story', 'Histoire'),
  Choice(Icons.bed, 'Bedtime', 'Dormir'),
];

class AppData extends ChangeNotifier {
  Role? role;
  String userName = '';
  String userEmail = '';
  /// Keeps the child out of the parent's side. The parent can change it in the profile.
  static const samplePin = '1234';
  String pin = samplePin;
  final List<Child> children = [];
  final List<Visit> visits = [];

  AppData() {
    final now = DateTime.now();
    const how = 'How do you feel?';
    final adam = Child(fullName: 'Adam', dateOfBirth: '14/03/2019', gender: 'Male')
      ..stars = 4
      ..answers.addAll([
        Answer('What do you want?', wishes[0], now.subtract(const Duration(hours: 1))),
        Answer(how, feelings[0], now.subtract(const Duration(hours: 2))),
        Answer(how, feelings[3], now.subtract(const Duration(days: 1, hours: 3))),
        Answer(how, feelings[0], now.subtract(const Duration(days: 1, hours: 8))),
        Answer(how, feelings[5], now.subtract(const Duration(days: 2, hours: 4))),
      ])
      ..day.addAll([DayStep(daySteps[0], done: true), DayStep(daySteps[2], done: true), DayStep(daySteps[4]), DayStep(daySteps[5]), DayStep(daySteps[8])])
      ..advice.add('Keep the same picture cards this week, then add two new ones.')
      ..chat.addAll(const [
        Message('Hello, how was this week?', Role.doctor),
        Message('Better. The picture cards helped at breakfast.', Role.parent),
        Message('Good. Let us keep the same cards one more week.', Role.doctor),
      ]);
    final lina = Child(fullName: 'Lina', dateOfBirth: '02/09/2020', gender: 'Female')
      ..stars = 2
      ..answers.addAll([Answer(how, feelings[0], now.subtract(const Duration(hours: 5))), Answer(how, feelings[1], now.subtract(const Duration(days: 1)))])
      ..day.addAll([DayStep(daySteps[0], done: true), DayStep(daySteps[1]), DayStep(daySteps[7])])
      ..chat.add(const Message('Lina slept well after the story.', Role.parent));
    children.addAll([adam, lina]);
    visits.add(Visit(lina, DateTime(now.year, now.month, now.day + 2, 10)));
  }

  /// Runs a change and redraws every screen that shows the data.
  void change(VoidCallback edit) {
    edit();
    notifyListeners();
  }
}

final data = AppData();
final languageManager = ValueNotifier<String>('en');
String t(String en, String fr) => languageManager.value == 'fr' ? fr : en;

String two(int n) => n.toString().padLeft(2, '0');
String when(DateTime d) => '${two(d.day)}/${two(d.month)}  ${two(d.hour)}:${two(d.minute)}';
