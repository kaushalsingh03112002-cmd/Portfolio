import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyPortfolioApp());
}

class MyPortfolioApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Portfolio',
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.deepPurple,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: PortfolioScreen(),
    );
  }
}

class PortfolioScreen extends StatefulWidget {
  @override
  _PortfolioScreenState createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen>
    with SingleTickerProviderStateMixin {
  final skills = [
    "Flutter",
    "Dart",
    "Git",
    "Rest APIs",
    "C/C++",
    "Java",
    "HTML",
    "CSS"
  ];

  final projects = [
    "AI Chat Assistant",
    "File Converter App",
  ];

  late AnimationController _controller;
  final int _numParticles = 50;
  final Random _rnd = Random();
  late List<Offset> _particles;
  late List<double> _particleSizes;

  final ScrollController _scrollController = ScrollController();

  // Section keys
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: Duration(milliseconds: 1200));
    _controller.forward();

    _particles = List.generate(
        _numParticles, (_) => Offset(_rnd.nextDouble(), _rnd.nextDouble()));
    _particleSizes =
        List.generate(_numParticles, (_) => _rnd.nextDouble() * 4 + 2);
  }

  void _scrollToSection(GlobalKey key) {
    Scrollable.ensureVisible(
      key.currentContext!,
      duration: Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _exportPDF(BuildContext context) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Kaushal Singh",
                  style: pw.TextStyle(
                      fontSize: 28, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 12),
              pw.Text("Aspiring Software Developer | Flutter Enthusiast",
                  style: pw.TextStyle(fontSize: 18)),
              pw.SizedBox(height: 20),
              pw.Text("Skills:",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text(skills.join(", ")),
              pw.SizedBox(height: 20),
              pw.Text("Projects:",
                  style: pw.TextStyle(
                      fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: projects.map((p) => pw.Text("• $p")).toList()),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw "Could not launch $url";
    }
  }

  Widget _animatedCard({required Widget child}) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 800),
      curve: Curves.easeOut,
      builder: (context, double value, _) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
              offset: Offset(0, 50 * (1 - value)), child: child),
        );
      },
      child: child,
    );
  }

  Widget _hoverableCard({required Widget child}) {
    return _HoverCard(child: child);
  }

  Widget _buildCard(
      {required IconData icon,
        required String title,
        required Widget content,
        Color? color}) {
    return _animatedCard(
      child: _hoverableCard(
        child: Card(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 8,
          color: color ?? Colors.white,
          margin: EdgeInsets.symmetric(vertical: 12, horizontal: 20),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: Colors.deepPurple, size: 22),
                    SizedBox(width: 8),
                    Text(title,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple)),
                  ],
                ),
                SizedBox(height: 12),
                content,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 220, // Reduced height for better card visibility
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.deepPurple.shade400, Colors.purple.shade200],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _ParticlePainter(_particles, _particleSizes),
          ),
        ),
        Positioned.fill(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage("assets/profile.jpg"),
              ),
              SizedBox(height: 16),
              Text(
                "Kaushal Singh",
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: 6),
              Text(
                "Aspiring Software Developer | Flutter Enthusiast",
                style: TextStyle(fontSize: 16, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _animatedChips() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: skills.map((skill) {
        return _HoverChip(skill: skill);
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgGradient = LinearGradient(
      colors: [Colors.deepPurple.shade50, Colors.blue.shade50],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text("Portfolio"),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _exportPDF(context),
        icon: Icon(Icons.picture_as_pdf),
        label: Text("Export Resume"),
      ),
      body: Column(
        children: [
          // Navigation buttons
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                  onPressed: () => _scrollToSection(_aboutKey),
                  child: Text("About")),
              TextButton(
                  onPressed: () => _scrollToSection(_skillsKey),
                  child: Text("Skills")),
              TextButton(
                  onPressed: () => _scrollToSection(_projectsKey),
                  child: Text("Projects")),
              TextButton(
                  onPressed: () => _scrollToSection(_contactKey),
                  child: Text("Contact")),
            ],
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(gradient: bgGradient),
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    _buildHeroSection(context),
                    SizedBox(height: 20), // Ensures cards are visible immediately

                    // Animated scroll sections
                    Container(
                        key: _aboutKey,
                        child: AnimatedSection(
                            child: _buildCard(
                              icon: Icons.person,
                              title: "About Me",
                              content: Text(
                                "Kaushal Singh - Aspiring Software Developer specializing in building efficient mobile applications with Flutter.",
                                style: TextStyle(fontSize: 16),
                              ),
                            ))),

                    Container(
                        key: _skillsKey,
                        child: AnimatedSection(
                            child: _buildCard(
                              icon: Icons.code,
                              title: "Skills",
                              content: _animatedChips(),
                            ))),

                    Container(
                        key: _projectsKey,
                        child: AnimatedSection(
                            child: _buildCard(
                              icon: Icons.work,
                              title: "Projects",
                              content: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: projects
                                    .map((p) => ListTile(
                                  leading: Icon(Icons.check_circle,
                                      color: Colors.deepPurple),
                                  title: Text(p,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w500)),
                                ))
                                    .toList(),
                              ),
                            ))),

                    Container(
                        key: _contactKey,
                        child: AnimatedSection(
                            child: _buildCard(
                              icon: Icons.contact_mail,
                              title: "Contact",
                              content: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("📧 Email: kaushalsingh03112002@gmail.com"),
                                  SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () =>
                                        _launchURL("www.linkedin.com/in/kaushalsingh2002"),
                                    child: Text(
                                      "🔗 LinkedIn Profile",
                                      style: TextStyle(
                                          color: Colors.blue,
                                          decoration: TextDecoration.underline),
                                    ),
                                  ),
                                ],
                              ),
                            ))),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// HoverCard widget
class _HoverCard extends StatefulWidget {
  final Widget child;
  _HoverCard({required this.child});

  @override
  State<_HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<_HoverCard> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        transform: _hovering
            ? Matrix4.translationValues(0, -8, 0)
            : Matrix4.identity(),
        decoration: BoxDecoration(
          boxShadow: _hovering
              ? [
            BoxShadow(
                color: Colors.black26, blurRadius: 20, offset: Offset(0, 8))
          ]
              : [
            BoxShadow(
                color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

// HoverChip widget
class _HoverChip extends StatefulWidget {
  final String skill;
  _HoverChip({required this.skill});

  @override
  State<_HoverChip> createState() => _HoverChipState();
}

class _HoverChipState extends State<_HoverChip> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _hovering ? Colors.deepPurple.shade300 : Colors.deepPurple.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          widget.skill,
          style: TextStyle(
            color: _hovering ? Colors.white : Colors.deepPurple.shade900,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// Particle painter
class _ParticlePainter extends CustomPainter {
  final List<Offset> particles;
  final List<double> sizes;

  _ParticlePainter(this.particles, this.sizes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.5);
    for (int i = 0; i < particles.length; i++) {
      final offset = Offset(particles[i].dx * size.width,
          particles[i].dy * size.height);
      canvas.drawCircle(offset, sizes[i], paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Animated scroll section
class AnimatedSection extends StatefulWidget {
  final Widget child;
  const AnimatedSection({required this.child, super.key});

  @override
  State<AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<AnimatedSection> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // Animate immediately on build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _visible = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: Duration(milliseconds: 700),
      opacity: _visible ? 1 : 0,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 700),
        transform: Matrix4.translationValues(0, _visible ? 0 : 50, 0),
        child: widget.child,
      ),
    );
  }
}
