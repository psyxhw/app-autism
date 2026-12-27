import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'data.dart';
import 'shared.dart';
import 'ui.dart';

void main() => runApp(const AmmelApp());

class AmmelApp extends StatelessWidget {
  const AmmelApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: languageManager,
    builder: (context, language, _) => MaterialApp(
      key: ValueKey(language), // redraws every screen in the new language
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto', colorScheme: ColorScheme.fromSeed(seedColor: orange)),
      home: homeOf(data.role),
    ),
  );
}

/// Sample accounts. New ones are kept in memory only.
final List<Map<String, String>> registeredUsers = [
  {'name': 'Sample parent', 'email': 'parent@ammel.app', 'password': 'visitor', 'role': 'Parent'},
  {'name': 'Sample doctor', 'email': 'doctor@ammel.app', 'password': 'visitor', 'role': 'Doctor'},
];

void enter(BuildContext context, Map<String, String> user) {
  data.role = user['role'] == 'Doctor' ? Role.doctor : Role.parent;
  data.userName = user['name']!;
  data.userEmail = user['email']!;
  openOnly(context, homeOf(data.role));
}

/// First screen: which side of the app?
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
      Image.asset('images/sss.png', height: 150),
      const Text('Ammel', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: brown)),
      Text(t('Who is using the app?', 'Qui utilise l’application ?'), style: const TextStyle(fontSize: 18, color: brown)),
      const SizedBox(height: 22),
      Tile(Icons.family_restroom, 'Parent', note: t('Follow your child, talk to the doctor', 'Suivre son enfant, parler au médecin'), onTap: () => enter(context, registeredUsers[0])),
      Tile(Icons.child_care, t('Child', 'Enfant'), note: t('Picture cards, my day, games', 'Cartes en images, ma journée, jeux'), color: const Color(0xFF4C87D9), onTap: () { data.role = Role.child; openOnly(context, homeOf(Role.child)); }),
      Tile(Icons.medical_services_outlined, t('Doctor', 'Médecin'), note: t('Patients, advice, visits', 'Patients, conseils, rendez-vous'), color: const Color(0xFF2E8B74), onTap: () => enter(context, registeredUsers[1])),
      const SizedBox(height: 6),
      Wrap(alignment: WrapAlignment.center, children: [
        TextButton(onPressed: () => open(context, const WelcomeBackScreen()), child: Text(t('Log in', 'Connexion'))),
        TextButton(onPressed: () => open(context, const RegisterScreen()), child: Text(t('Sign up', 'S’inscrire'))),
        TextButton(onPressed: () => languageManager.value = t('fr', 'en'), child: Text(t('Français', 'English'))),
      ]),
    ])))),
  );
}

class WelcomeBackScreen extends StatefulWidget {
  const WelcomeBackScreen({super.key});
  @override
  State<WelcomeBackScreen> createState() => _WelcomeBackScreenState();
}

class _WelcomeBackScreenState extends State<WelcomeBackScreen> {
  final email = TextEditingController(text: registeredUsers.last['email']);
  final password = TextEditingController(text: registeredUsers.last['password']);
  bool hidden = true;

  void logIn() {
    final found = registeredUsers.where((u) => u['email'] == email.text.trim() && u['password'] == password.text.trim());
    if (found.isEmpty) return say(context, t('Wrong email or password', 'Email ou mot de passe incorrect'));
    enter(context, found.last);
  }

  InputDecoration field(String hint, IconData icon) => InputDecoration(hintText: hint, prefixIcon: Icon(icon, color: const Color(0xFFB08D68)), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(28), child: Column(children: [
      Image.asset('images/sss.png', height: 170),
      Text(t('Welcome back', 'Bon retour'), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: brown)),
      const SizedBox(height: 26),
      TextField(controller: email, decoration: field('Email', Icons.email_outlined)),
      const SizedBox(height: 14),
      TextField(controller: password, obscureText: hidden, onSubmitted: (_) => logIn(), decoration: field(t('Password', 'Mot de passe'), Icons.lock_outline).copyWith(
        suffixIcon: TextButton(onPressed: () => setState(() => hidden = !hidden), child: Text(hidden ? t('Show', 'Voir') : t('Hide', 'Cacher'))),
      )),
      const SizedBox(height: 24),
      MainButton(t('Log in', 'Connexion'), logIn),
      TextButton(onPressed: () => open(context, const RegisterScreen()), child: Text(t('No account? Sign up', 'Pas de compte ? S’inscrire'))),
      TextButton(onPressed: () => openOnly(context, const StartScreen()), child: Text(t('Back to the start', 'Retour au début'))),
    ])))),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  String selectedRole = 'Parent';

  void _handleCreateAccount() {
    if ([nameController, emailController, passController].any((c) => c.text.trim().isEmpty)) {
      say(context, t('Please fill all fields', 'Veuillez tout remplir'));
      return;
    }
    registeredUsers.add({'name': nameController.text.trim(), 'email': emailController.text.trim(), 'password': passController.text.trim(), 'role': selectedRole});
    if (selectedRole == 'Doctor') {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorVerificationScreen()));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const ThankYouPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3E7),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          children: [
            const Text("Ammel", style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            _regField(nameController, t('Full name', 'Nom complet')), const SizedBox(height: 16),
            _regField(emailController, 'Email'), const SizedBox(height: 16),
            _regField(passController, t('Password', 'Mot de passe'), isPass: true),
            const SizedBox(height: 24),
            Row(children: [_roleCard("Parent", Icons.person_outline), const SizedBox(width: 16), _roleCard("Doctor", Icons.person_search_outlined)]),
            const SizedBox(height: 40),
            SizedBox(width: double.infinity, height: 55, child: ElevatedButton(onPressed: _handleCreateAccount, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF7B045), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))), child: Text(t('Create account', 'Créer un compte'), style: const TextStyle(color: brown, fontWeight: FontWeight.bold)))),
          ],
        ),
      ),
    );
  }

  Widget _regField(TextEditingController ctrl, String h, {bool isPass = false}) => TextField(controller: ctrl, obscureText: isPass, decoration: InputDecoration(hintText: h, filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none)));
  Widget _roleCard(String name, IconData i) => Expanded(child: GestureDetector(onTap: () => setState(() => selectedRole = name), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: selectedRole == name ? Border.all(color: const Color(0xFFF7B045), width: 2) : null), child: Column(children: [Icon(i, color: const Color(0xFFD4B99B)), Text(name == 'Doctor' ? t('Doctor', 'Médecin') : 'Parent', style: const TextStyle(color: brown))]))));
}
class DoctorVerificationScreen extends StatefulWidget {
  const DoctorVerificationScreen({super.key});
  @override
  State<DoctorVerificationScreen> createState() => _DoctorVerificationScreenState();
}

class _DoctorVerificationScreenState extends State<DoctorVerificationScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _doctorImages = [];
  final List<XFile> _certificateImages = [];

  Future<void> _pickImage(bool isCert) async {
    final List<XFile> selected = await _picker.pickMultiImage();
    if (selected.isNotEmpty) {
      setState(() => isCert ? _certificateImages.addAll(selected) : _doctorImages.addAll(selected));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3E7),
      body: SingleChildScrollView(
        child: Column(children: [
          const SizedBox(height: 60),
          Center(child: Image.asset('images/nnn.png', height: 180)),
          Text(t('Doctor, please add:', 'Docteur, veuillez ajouter :'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 30),
          _uploadRow(t('Your photo', 'Votre photo'), _doctorImages, false),
          const SizedBox(height: 30),
          _uploadRow(t('Your medical certificate', 'Votre certificat médical'), _certificateImages, true),
          const SizedBox(height: 50),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ThankYouPage())),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF7B045),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                    child: Text(t('Continue', 'Continuer'), style: const TextStyle(color: brown, fontWeight: FontWeight.bold))
                )
            ),
          ),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('Clicked by mistake? Go back', 'Erreur ? Revenir'), style: const TextStyle(color: Colors.brown))
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _uploadRow(String label, List<XFile> list, bool isCert) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label),
      const SizedBox(height: 10),
      Row(children: [
        GestureDetector(onTap: () => _pickImage(isCert), child: Image.asset('images/ddd.png', height: 50)),
        const SizedBox(width: 15),
        Expanded(
            child: Wrap(
                spacing: 8,
                children: list.asMap().entries.map((e) => Stack(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(e.value.path, height: 50, width: 50, fit: BoxFit.cover)),
                  Positioned(
                      top: -2,
                      right: -2,
                      child: GestureDetector(
                          onTap: () => setState(() => list.removeAt(e.key)),
                          child: const CircleAvatar(radius: 8, backgroundColor: Colors.red, child: Icon(Icons.close, size: 12, color: Colors.white))
                      )
                  ),
                ])).toList()
            )
        ),
      ]),
    ]),
  );
}
class ThankYouPage extends StatelessWidget {
  const ThankYouPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F3E7),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                  t('Thank you, your account is ready', 'Merci, votre compte est prêt'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 20),
              Text(
                  t('Log in with the email and password you chose.', 'Connectez-vous avec l’email et le mot de passe choisis.'),
                  textAlign: TextAlign.center
              ),
              const SizedBox(height: 50),
              ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeBackScreen()),
                        (r) => false
                ),
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF7B045),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
                child: Text(t('Return to login', 'Retour à la connexion'), style: const TextStyle(color: brown, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }
}
