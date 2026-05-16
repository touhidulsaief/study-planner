import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:ui';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://wxcwrjezduhdnwysnien.supabase.co',
    anonKey: 'sb_publishable_ddUkeuoJzb634jlRIPceBA_FEnE7fBt',
  );
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

const kBg      = Color(0xFF060818);
const kGlass   = Color(0x1AFFFFFF);
const kTeal    = Color(0xFF00D4AA);
const kEmerald = Color(0xFF00FF87);
const kBlue    = Color(0xFF4F8EF7);
const kText    = Colors.white;
const kMuted   = Color(0xFF8B9BAD);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Study Planner',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: kBg,
      colorScheme: const ColorScheme.dark(primary: kTeal),
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: supabase.auth.onAuthStateChange,
    builder: (_, __) => supabase.auth.currentSession != null
        ? const HomeScreen()
        : const LoginScreen(),
  );
}

// ── AURORA BACKGROUND ───────────────────────────────────────
class AuroraBg extends StatelessWidget {
  final Widget child;
  const AuroraBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(children: [
    Container(color: kBg),
    Positioned(top: -100, left: -80,  child: _blob(320, const Color(0x2200D4AA))),
    Positioned(bottom: -80, right: -60, child: _blob(280, const Color(0x224F8EF7))),
    Positioned(top: 200,  right: -40, child: _blob(200, const Color(0x1A00FF87))),
    child,
  ]);

  Widget _blob(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, Colors.transparent]),
    ),
  );
}

// ── GLASS CARD ──────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final BorderRadius? radius;
  const GlassCard({super.key, required this.child, this.padding, this.radius});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: radius ?? BorderRadius.circular(20),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kGlass,
          borderRadius: radius ?? BorderRadius.circular(20),
          border: Border.all(color: const Color(0x14FFFFFF)),
        ),
        child: child,
      ),
    ),
  );
}

// ── GRADIENT BUTTON ─────────────────────────────────────────
class GradBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  const GradBtn({super.key, required this.label, this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: loading ? null : onTap,
    child: Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kTeal, kBlue]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: kTeal.withAlpha(90), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Center(
        child: loading
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                color: Colors.white, letterSpacing: 0.5)),
      ),
    ),
  );
}

// ── GLASS TEXT FIELD ────────────────────────────────────────
class GlassField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  const GlassField({super.key, required this.controller,
      required this.label, required this.icon, this.obscure = false});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: kText, fontSize: 15),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: kMuted, fontSize: 14),
          prefixIcon: Icon(icon, color: kTeal, size: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          filled: true,
          fillColor: const Color(0x0FFFFFFF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x14FFFFFF)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x14FFFFFF)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kTeal, width: 1.5),
          ),
        ),
      ),
    ),
  );
}

// ── LOGIN SCREEN ────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email    = TextEditingController();
  final _password = TextEditingController();
  bool _isLogin   = true;
  bool _loading   = false;

  Future<void> _submit() async {
    if (_email.text.isEmpty || _password.text.isEmpty) {
      _snack('Please fill all fields'); return;
    }
    setState(() => _loading = true);
    try {
      if (_isLogin) {
        await supabase.auth.signInWithPassword(
          email: _email.text.trim(), password: _password.text.trim());
      } else {
        await supabase.auth.signUp(
          email: _email.text.trim(), password: _password.text.trim());
        if (mounted) {
          _snack('✅ Account created! Please login.');
          setState(() => _isLogin = true);
        }
      }
    } on AuthException catch (e) {
      if (mounted) _snack(e.message);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFF1A1A2E)));

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuroraBg(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [kTeal.withAlpha(77), Colors.transparent]),
                  border: Border.all(color: kTeal.withAlpha(100), width: 1.5),
                ),
                child: const Icon(Icons.auto_stories_rounded, size: 40, color: kTeal),
              ),
              const SizedBox(height: 20),
              ShaderMask(
                shaderCallback: (b) => const LinearGradient(
                  colors: [kTeal, kBlue]).createShader(b),
                child: Text(
                  _isLogin ? 'Welcome Back' : 'Get Started',
                  style: const TextStyle(fontSize: 30,
                      fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isLogin ? 'Login to continue your journey'
                         : 'Create your study account',
                style: const TextStyle(color: kMuted, fontSize: 14),
              ),
              const SizedBox(height: 36),
              GlassCard(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  GlassField(controller: _email,
                      label: 'Email Address', icon: Icons.alternate_email_rounded),
                  const SizedBox(height: 14),
                  GlassField(controller: _password,
                      label: 'Password', icon: Icons.lock_outline_rounded, obscure: true),
                  const SizedBox(height: 24),
                  GradBtn(
                    label: _isLogin ? 'Login' : 'Create Account',
                    onTap: _submit, loading: _loading),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => setState(() => _isLogin = !_isLogin),
                    child: RichText(text: TextSpan(children: [
                      TextSpan(
                        text: _isLogin ? "Don't have an account? "
                                       : 'Already have an account? ',
                        style: const TextStyle(color: kMuted, fontSize: 13),
                      ),
                      TextSpan(
                        text: _isLogin ? 'Register' : 'Login',
                        style: const TextStyle(color: kTeal, fontSize: 13,
                            fontWeight: FontWeight.w700),
                      ),
                    ])),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    ),
  );
}

// ── HOME SCREEN ─────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _tasks = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final data = await supabase.from('tasks').select()
        .eq('user_id', supabase.auth.currentUser!.id)
        .order('created_at', ascending: false);
    setState(() {
      _tasks   = List<Map<String, dynamic>>.from(data);
      _loading = false;
    });
  }

  Future<void> _openDialog({Map<String, dynamic>? task}) async {
    final sub = TextEditingController(text: task?['subject'] ?? '');
    final top = TextEditingController(text: task?['topic']   ?? '');
    await showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: AuroraBg(
          child: GlassCard(
            child: Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kTeal.withAlpha(38),
                    borderRadius: BorderRadius.circular(10)),
                  child: Icon(task == null
                      ? Icons.add_task : Icons.edit_note_rounded,
                      color: kTeal, size: 20),
                ),
                const SizedBox(width: 10),
                Text(task == null ? 'New Task' : 'Edit Task',
                  style: const TextStyle(color: kText, fontSize: 18,
                      fontWeight: FontWeight.w700)),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close_rounded, color: kMuted, size: 22)),
              ]),
              const SizedBox(height: 20),
              GlassField(controller: sub, label: 'Subject', icon: Icons.book_outlined),
              const SizedBox(height: 12),
              GlassField(controller: top, label: 'Topic / Description',
                  icon: Icons.notes_rounded),
              const SizedBox(height: 20),
              GradBtn(
                label: task == null ? 'Add Task' : 'Save Changes',
                onTap: () async {
                  if (sub.text.isEmpty || top.text.isEmpty) return;
                  if (task == null) {
                    await supabase.from('tasks').insert({
                      'user_id': supabase.auth.currentUser!.id,
                      'subject': sub.text.trim(),
                      'topic':   top.text.trim(),
                      'is_done': false,
                    });
                  } else {
                    await supabase.from('tasks').update({
                      'subject': sub.text.trim(),
                      'topic':   top.text.trim(),
                    }).eq('id', task['id']);
                  }
                  if (mounted) Navigator.pop(context);
                  _fetch();
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _toggle(Map<String, dynamic> t) async {
    await supabase.from('tasks')
        .update({'is_done': !t['is_done']}).eq('id', t['id']);
    _fetch();
  }

  Future<void> _delete(String id) async {
    await supabase.from('tasks').delete().eq('id', id);
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final done  = _tasks.where((t) => t['is_done'] == true).length;
    final total = _tasks.length;
    final pct   = total == 0 ? 0.0 : done / total;

    return Scaffold(
      body: AuroraBg(
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            // TOP BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                        colors: [kTeal, kBlue]).createShader(b),
                    child: const Text('Study Planner',
                      style: TextStyle(fontSize: 22,
                          fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  Text(supabase.auth.currentUser?.email ?? '',
                    style: const TextStyle(color: kMuted, fontSize: 12)),
                ]),
                const Spacer(),
                GestureDetector(
                  onTap: () async => await supabase.auth.signOut(),
                  child: GlassCard(
                    padding: const EdgeInsets.all(10),
                    child: const Icon(Icons.logout_rounded, color: kMuted, size: 20),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 20),

            // PROGRESS CARD
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kTeal.withAlpha(64), kBlue.withAlpha(51)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kTeal.withAlpha(64)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Overall Progress',
                          style: TextStyle(color: kMuted, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text('$done of $total tasks completed',
                        style: const TextStyle(color: kText, fontSize: 18,
                            fontWeight: FontWeight.w700)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: kTeal.withAlpha(38),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kTeal.withAlpha(77)),
                      ),
                      child: Text('${(pct * 100).round()}%',
                        style: const TextStyle(color: kTeal, fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Stack(children: [
                    Container(height: 6,
                      decoration: BoxDecoration(color: Colors.white12,
                          borderRadius: BorderRadius.circular(10))),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      height: 6,
                      width: (MediaQuery.of(context).size.width - 84) * pct,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [kTeal, kBlue]),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [BoxShadow(color: kTeal.withAlpha(128), blurRadius: 8)],
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Row(children: [
                    _chip(Icons.radio_button_unchecked, '${total - done} Pending', kMuted),
                    const SizedBox(width: 10),
                    _chip(Icons.check_circle_outline, '$done Done', kEmerald),
                  ]),
                ]),
              ),
            ),

            const SizedBox(height: 20),

            // SECTION TITLE
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                const Text('My Tasks',
                  style: TextStyle(color: kText, fontSize: 16, fontWeight: FontWeight.w700)),
                const Spacer(),
                GestureDetector(
                  onTap: () => _openDialog(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [kTeal, kBlue]),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: kTeal.withAlpha(90),
                          blurRadius: 12, offset: const Offset(0, 4))],
                    ),
                    child: const Row(children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text('Add Task', style: TextStyle(color: Colors.white,
                          fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 12),

            // TASK LIST
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: kTeal))
                  : _tasks.isEmpty
                      ? Center(child: Column(
                          mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.inbox_outlined, size: 64,
                              color: kMuted.withAlpha(100)),
                          const SizedBox(height: 12),
                          const Text('No tasks yet',
                              style: TextStyle(color: kMuted, fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          const Text('Tap "Add Task" to get started 🎯',
                              style: TextStyle(color: kMuted, fontSize: 13)),
                        ]))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                          itemCount: _tasks.length,
                          itemBuilder: (_, i) {
                            final t    = _tasks[i];
                            final isDone = t['is_done'] as bool;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GlassCard(
                                padding: const EdgeInsets.all(16),
                                child: Row(children: [
                                  GestureDetector(
                                    onTap: () => _toggle(t),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      width: 26, height: 26,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: isDone ? const LinearGradient(
                                            colors: [kTeal, kBlue]) : null,
                                        border: Border.all(
                                          color: isDone ? Colors.transparent
                                              : kMuted.withAlpha(100),
                                          width: 2),
                                      ),
                                      child: isDone
                                          ? const Icon(Icons.check_rounded,
                                              color: Colors.white, size: 14)
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                    Text(t['subject'], style: TextStyle(
                                      color: isDone ? kMuted : kText,
                                      fontSize: 15, fontWeight: FontWeight.w600,
                                      decoration: isDone
                                          ? TextDecoration.lineThrough : null,
                                      decorationColor: kMuted,
                                    )),
                                    const SizedBox(height: 3),
                                    Text(t['topic'],
                                      style: const TextStyle(color: kMuted, fontSize: 12)),
                                  ])),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: (isDone ? kMuted : kTeal).withAlpha(30),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: (isDone ? kMuted : kTeal).withAlpha(51)),
                                    ),
                                    child: Text(isDone ? 'Done' : 'Active',
                                      style: TextStyle(
                                          color: isDone ? kMuted : kTeal,
                                          fontSize: 11, fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _openDialog(task: t),
                                    child: Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        color: kBlue.withAlpha(30),
                                        borderRadius: BorderRadius.circular(9)),
                                      child: const Icon(Icons.edit_outlined,
                                          color: kBlue, size: 16),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () => _delete(t['id']),
                                    child: Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withAlpha(30),
                                        borderRadius: BorderRadius.circular(9)),
                                      child: const Icon(Icons.delete_outline_rounded,
                                          color: Colors.redAccent, size: 16),
                                    ),
                                  ),
                                ]),
                              ),
                            );
                          },
                        ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withAlpha(25),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withAlpha(51)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: color, size: 13),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(color: color, fontSize: 12,
          fontWeight: FontWeight.w600)),
    ]),
  );
}