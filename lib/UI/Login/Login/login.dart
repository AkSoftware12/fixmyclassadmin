import 'dart:async';
import 'dart:ui';
import 'package:fixmyclass/Utils/string.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../BaseUrl/baseurl.dart';
import '../../../Utils/color.dart';
import '../Otp/otp.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _sendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final mobileNo = _phoneController.text.trim();

      final response = await http.post(
        Uri.parse(ApiRoutes.login),
        body: {"mobile_no": mobileNo},
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        if (mounted) {
          setState(() => _isLoading = false);
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => OTPVerificationScreen(
                mobileNo: mobileNo,
              ),
            ),
          );
        }
      } else {
        _showError(data["message"] ?? "Failed to send OTP");
      }
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearPhoneNumber() {
    _phoneController.clear();
    setState(() {});
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ FIX 1: resizeToAvoidBottomInset=true allows scaffold to shrink when keyboard opens
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Background gradient (Positioned so it stays fixed behind scroll) ──
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.55,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.sp),
                  bottomRight: Radius.circular(20.sp),
                ),
                gradient: LinearGradient(
                  colors: [AppColors.navyBlue, AppColors.navyBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.topRight,
                ),
              ),
            ),
          ),

          // ✅ FIX 2: Column with Expanded + SingleChildScrollView so keyboard pushes content up smoothly
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  // ✅ FIX 3: Drag to dismiss keyboard for better UX
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Top header section ──────────────────────────
                      Padding(
                        padding: EdgeInsets.only(
                          left: 20.sp,
                          right: 20.sp,
                          top: 50.sp,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                text: "Let's start with\nyour ",
                                style: GoogleFonts.poppins(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'mobile number',
                                    style: GoogleFonts.openSans(
                                      fontSize: 22.sp,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      fontStyle: FontStyle.normal,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 12.sp),

                            Text(
                              'A 6-digit OTP will be sent directly to your\nWhatsApp — no SIM card or email needed.',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5.sp,
                                fontWeight: FontWeight.w300,
                                color: Colors.white.withOpacity(0.6),
                                height: 1.6,
                                fontStyle: FontStyle.normal,
                              ),
                            ),

                            SizedBox(height: 18.sp),

                            Wrap(
                              spacing: 5.sp,
                              runSpacing: 5.sp,
                              children: [
                                _InfoChip(
                                  icon: Icons.whatshot_outlined,
                                  label: 'via WhatsApp',
                                  iconColor: const Color(0xFF86EFAC),
                                  bgColor: const Color(0x2625D366),
                                  borderColor: const Color(0x4D25D366),
                                  textColor: const Color(0xFF86EFAC),
                                ),
                                const _InfoChip(
                                  icon: Icons.pin_rounded,
                                  label: '6-digit OTP',
                                  iconColor: Color(0xFF93C5FD),
                                  bgColor: Color(0x2660A5FA),
                                  borderColor: Color(0x4D60A5FA),
                                  textColor: Color(0xFF93C5FD),
                                ),
                                const _InfoChip(
                                  icon: Icons.access_time_rounded,
                                  label: 'Expires in 1 min',
                                  iconColor: Color(0xFFFDE68A),
                                  bgColor: Color(0x26FBBF24),
                                  borderColor: Color(0x40FBBF24),
                                  textColor: Color(0xFFFDE68A),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // ── Login Card + Terms ───────────────────────────
                      Form(
                        key: _formKey,
                        child: Padding(
                          padding:  EdgeInsets.only(top:68.sp),
                          child: Column(
                            children: [
                              _LoginCard(
                                phoneController: _phoneController,
                                isLoading: _isLoading,
                                onSendOTP: _sendOTP,
                                onChanged: () => setState(() {}),
                              ),

                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 40.sp),
                                child: RichText(
                                  textAlign: TextAlign.center,
                                  text: TextSpan(
                                    text: 'By using your phone number you accept our ',
                                    style: GoogleFonts.roboto(
                                      color: AppColors.colorBlack,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 11.sp,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Terms & Conditions',
                                        style: GoogleFonts.roboto(
                                          color: Colors.red,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11.sp,
                                          decoration: TextDecoration.underline,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            print("Terms & Conditions Clicked");
                                          },
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(height: 16.sp),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Footer (always pinned at bottom, above keyboard) ──
              Container(
                height: 50.sp,
                color: AppColors.navyBlue,
                child: Center(
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: 'Provided by ',
                      style: GoogleFonts.poppins(
                        color: AppColors.colorWhite,
                        fontWeight: FontWeight.w500,
                        fontSize: 10.sp,
                      ),
                      children: [
                        TextSpan(
                          text: 'Ak Software',
                          style: GoogleFonts.poppins(
                            color: Colors.lightBlueAccent,
                            fontWeight: FontWeight.w600,
                            fontSize: 11.sp,
                            decoration: TextDecoration.none,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              print("Ak Software Clicked");
                            },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  final TextEditingController phoneController;
  final bool isLoading;
  final VoidCallback onSendOTP;
  final VoidCallback onChanged;

  const _LoginCard({
    required this.phoneController,
    required this.isLoading,
    required this.onSendOTP,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: Offset(0, -36.sp),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.sp),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.sp),
            border: Border.all(width: 1, color: Colors.grey.shade400),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top curved banner with logo ──────────────────────
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28.sp),
                  topRight: Radius.circular(28.sp),
                ),
                child: SizedBox(
                  height: 120.sp,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF2563EB)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: CustomPaint(
                          size: Size(double.infinity, 78.sp),
                          painter: _WavePainter(),
                        ),
                      ),
                      Positioned(
                        top: 10.sp,
                        child: Container(
                          width: 100.sp,
                          height: 100.sp,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Image.asset('assets/applogo.jpg'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Rest of card content ─────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(24.sp, 0.sp, 24.sp, 24.sp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text(
                            AppStrings.appName,
                            style: GoogleFonts.syne(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0D1B6E),
                              letterSpacing: 0.3,
                            ),
                          ),
                          Text(
                            'STUDENT PORTAL',
                            style: GoogleFonts.dmSans(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey.shade500,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Divider(height: 32.sp, color: Colors.grey.shade100),

                    Text(
                      'PHONE NUMBER',
                      style: GoogleFonts.dmSans(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 10.sp),

                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      style: GoogleFonts.dmSans(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Enter 10-digit number',
                        hintStyle: GoogleFonts.dmSans(
                          fontSize: 14.sp,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w300,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8F9FF),
                        contentPadding: EdgeInsets.symmetric(vertical: 14.sp),
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.sp),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🇮🇳', style: TextStyle(fontSize: 20.sp)),
                              SizedBox(width: 8.sp),
                              Text(
                                '+91',
                                style: GoogleFonts.dmSans(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.black87,
                                ),
                              ),
                              SizedBox(width: 10.sp),
                              Container(
                                width: 1.2,
                                height: 22,
                                color: Colors.grey.shade300,
                              ),
                            ],
                          ),
                        ),
                        suffixIcon: phoneController.text.isNotEmpty
                            ? IconButton(
                          icon: Icon(Icons.close_rounded,
                              color: Colors.grey.shade400, size: 18.sp),
                          onPressed: () {
                            phoneController.clear();
                            onChanged();
                          },
                        )
                            : null,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.sp),
                          borderSide: const BorderSide(
                            color: Color(0xFFE0E7FF),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.sp),
                          borderSide: const BorderSide(
                            color: Color(0xFF2563EB),
                            width: 1.8,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.sp),
                          borderSide: const BorderSide(
                            color: Color(0xFFE53E3E),
                            width: 1.5,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14.sp),
                          borderSide: const BorderSide(
                            color: Color(0xFFE53E3E),
                            width: 1.8,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length != 10) {
                          return 'Please enter a valid 10-digit number';
                        }
                        return null;
                      },
                      onChanged: (_) => onChanged(),
                    ),

                    SizedBox(height: 10.sp),

                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.sp,
                            vertical: 3.sp,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF25D366),
                            borderRadius: BorderRadius.circular(6.sp),
                          ),
                          child: Text(
                            'WhatsApp',
                            style: GoogleFonts.dmSans(
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        SizedBox(width: 6.sp),
                        Text(
                          'OTP will be sent to this number',
                          style: GoogleFonts.dmSans(
                            fontSize: 11.sp,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 28.sp),

                    SizedBox(
                      width: double.infinity,
                      height: 52.sp,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0D1B6E), Color(0xFF2563EB)],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(16.sp),
                        ),
                        child: ElevatedButton(
                          onPressed: isLoading ? null : onSendOTP,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.sp),
                            ),
                          ),
                          child: isLoading
                              ? SizedBox(
                            width: 20.sp,
                            height: 20.sp,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                              : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Send OTP',
                                style: GoogleFonts.syne(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              SizedBox(width: 10.sp),
                              Container(
                                width: 30.sp,
                                height: 30.sp,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 16.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width / 2,
        -size.height * 0.6,
        size.width,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => false;
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 5.sp),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor, width: 1),
        borderRadius: BorderRadius.circular(8.sp),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 13.sp),
          SizedBox(width: 5.sp),
          Text(
            label,
            style: GoogleFonts.dmSans(
              fontSize: 11.sp,
              fontWeight: FontWeight.w400,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}