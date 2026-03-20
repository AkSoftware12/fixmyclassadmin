import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenWhiteState();
}

class _ProfileScreenWhiteState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> fade;
  late Animation<Offset> slide;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    fade = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(fade);
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f6ff),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // ---------------- Profile Card ----------------
              Column(
                children: [
                  const SizedBox(height: 12),
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.blue.shade50,
                    backgroundImage:
                    const AssetImage("assets/avatar_placeholder.png"),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    "Rahul Sharma",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "STU12345",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _chip("10th A"),
                      const SizedBox(width: 8),
                      _chip("NEET"),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),

              const SizedBox(height: 25),

              // ---------------- Quick Stats ----------------
              _sectionTitle("Quick Stats"),
              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _statCard("Attendance", "95%", Colors.green),
                  _statCard("Rank", "12", Colors.blue),
                  _statCard("Subjects", "5", Colors.orange),
                  _statCard("Next Test", "25 Oct", Colors.pink),
                ],
              ),

              // ---------------- Overview Tabs ----------------
              const SizedBox(height: 30),
              _sectionTitle("Overview"),
              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _tabItem("Overview", true),
                  _tabItem("Courses", false),
                  _tabItem("Reviews", false),
                  _tabItem("Certificates", false),
                ],
              ),

              const SizedBox(height: 25),

              // ---------------- Progress Chart ----------------
              _alignTitle("Progress"),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 150,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _bar(day: "Sat", p: 25, c: 50),
                          _bar(day: "Sun", p: 35, c: 48),
                          _bar(day: "Mon", p: 40, c: 55),
                          _bar(day: "Tue", p: 50, c: 60),
                          _bar(day: "Wed", p: 55, c: 62),
                          _bar(day: "Thu", p: 45, c: 58),
                          _bar(day: "Fri", p: 52, c: 60),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _legend(Colors.blue, "In Progress"),
                        const SizedBox(width: 20),
                        _legend(Colors.red, "Completed"),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ---------------- Courses In Progress ----------------
              _sectionTitle("Courses In Progress"),
              const SizedBox(height: 15),

              _courseCard(
                image: "assets/course_banner.png",
                title: "Learn Web Development",
                lessons: "24 Lessons",
                time: "2Hr 30Min",
              ),

              const SizedBox(height: 35),

              // ---------------- Personal Details ----------------
              _sectionTitle("Personal Details"),
              const SizedBox(height: 14),

              _infoTile(Icons.email, "Email", "rahul@example.com"),
              _infoTile(Icons.phone, "Phone", "+91 98765 43210"),
              _infoTile(Icons.location_on, "Address", "Mumbai, Maharashtra"),
              _infoTile(Icons.school, "School", "ABC High School"),

              const SizedBox(height: 35),

              // ---------------- Subjects ----------------
              _sectionTitle("Subjects"),
              const SizedBox(height: 12),

              _subject("Physics", "NEET Level", Colors.blue),
              _subject("Chemistry", "Organic + Physical", Colors.red),
              _subject("Biology", "Human Anatomy", Colors.green),
              _subject("English", "Grammar & Comprehension", Colors.orange),

              const SizedBox(height: 35),

              // ---------------- Buttons ----------------
              _mainButton("View Attendance", Icons.calendar_month, Colors.blue),
              const SizedBox(height: 12),
              _mainButton("View Performance", Icons.show_chart, Colors.green),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------- Widgets --------------------------------

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.blue.shade700),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Row(
      children: [
        Container(
          height: 30,
          width: 4,
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bolt_rounded, color: color, size: 30),
          const SizedBox(height: 8),
          Text(title,
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54)),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _tabItem(String title, bool active) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: active ? Colors.blue : Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        if (active)
          Container(
            height: 3,
            width: 30,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
          )
      ],
    );
  }

  Widget _alignTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _legend(Color color, String text) {
    return Row(
      children: [
        Container(
          height: 10,
          width: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
        )
      ],
    );
  }

  Widget _bar({required String day, required double p, required double c}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          height: c,
          width: 10,
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: p,
          width: 10,
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 6),
        Text(day,
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.black87)),
      ],
    );
  }

  Widget _courseCard({
    required String image,
    required String title,
    required String lessons,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: AssetImage(image),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.poppins(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.menu_book_rounded, color: Colors.blue, size: 16),
                    const SizedBox(width: 5),
                    Text(lessons,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: Colors.grey.shade700)),
                    const SizedBox(width: 15),
                    Icon(Icons.timer, color: Colors.red, size: 16),
                    const SizedBox(width: 5),
                    Text(time,
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: Colors.grey.shade700)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade600, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: Colors.grey.shade600)),
              Text(subtitle,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600)),
            ],
          )
        ],
      ),
    );
  }

  Widget _subject(String name, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.menu_book_rounded, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87)),
                Text(desc,
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mainButton(String text, IconData icon, Color color) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              text,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
