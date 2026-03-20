import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../BaseUrl/baseurl.dart';
import '../../../Utils/color.dart';
import '../../BottomNavigationBar/Student/studentBottomNvaigationBar.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String mobileNo;

  const OTPVerificationScreen({super.key, required this.mobileNo});

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final List<TextEditingController> _otpControllers =
  List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading = false;
  int _secondsRemaining = 60;
  late Timer _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        setState(() => _canResend = true);
        timer.cancel();
      }
    });
  }

  Future<String?> getDeviceToken() async {
    final fcm = FirebaseMessaging.instance;
    return await fcm.getToken();
  }

  Future<void> _verifyOTP() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length != 6) return;

    setState(() => _isLoading = true);

    try {
      final deviceToken = await getDeviceToken();
      final response = await http.post(
        Uri.parse(ApiRoutes.verifyOtp),
        body: {
          "contact": widget.mobileNo,
          "otp": otp,
          "device_id": deviceToken ?? "",
        },
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", data["token"]);
        await prefs.setString("user", jsonEncode(data["user"]));

        if (mounted) {
          setState(() => _isLoading = false);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => BottomNavigationBarScreen()),
          );
        }
      } else {
        _showInvalidOtpDialog();
      }
    } catch (e) {
      _showError("Error: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showInvalidOtpDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.55),
      transitionDuration: const Duration(milliseconds: 350),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
        );
        return ScaleTransition(
          scale: Tween<double>(begin: 0.75, end: 1.0).animate(curved),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      pageBuilder: (context, _, __) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: Colors.grey.shade400,
                  width: 1.2,
                ),
                // boxShadow: [
                //   BoxShadow(
                //     color: const Color(0xFFFF3B3B).withOpacity(0.15),
                //     blurRadius: 40,
                //     spreadRadius: 2,
                //     offset: const Offset(0, 8),
                //   ),
                //   BoxShadow(
                //     color: Colors.black.withOpacity(0.4),
                //     blurRadius: 20,
                //     offset: const Offset(0, 4),
                //   ),
                // ],
              ),
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Icon with glow ring
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFF3B3B).withOpacity(0.12),
                      border: Border.all(
                        color: const Color(0xFFFF3B3B).withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.lock_outlined,
                      color: Color(0xFFFF3B3B),
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  const Text(
                    'Incorrect OTP',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Subtitle
                  Text(
                    'The code you entered doesn\'t match.\nPlease check and try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 14.5,
                      height: 1.6,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Divider
                  Divider(color: Colors.white.withOpacity(0.08), height: 1),
                  const SizedBox(height: 20),

                  // Button Row
                  Row(
                    children: [
                      // Secondary - Cancel
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.12),
                              ),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Primary - Try Again
                      Expanded(
                        flex: 2,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF3B3B), Color(0xFFD62828)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF3B3B).withOpacity(0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Try Again',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
  void _onOTPChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    // backspace handled in onKeyEvent via RawKeyboardListener
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length == 6) _verifyOTP();
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_otpControllers[index].text.isEmpty && index > 0) {
        _otpControllers[index - 1].clear();
        _focusNodes[index - 1].requestFocus();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _resendOTP() {
    setState(() {
      _secondsRemaining = 60;
      _canResend = false;
    });
    _startTimer();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('OTP resent!')));
  }

  @override
  void dispose() {
    _timer.cancel();
    for (final c in _otpControllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Background gradient (same as LoginScreen) ──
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
                gradient:  LinearGradient(
                  colors: [AppColors.navyBlue, AppColors.navyBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.topRight,
                ),
              ),
            ),
          ),

          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Top header section (same structure as LoginScreen) ──
                      Padding(
                        padding: EdgeInsets.only(
                          left: 20.sp,
                          right: 20.sp,
                          top: 50.sp,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                text: "Enter the\n",
                                style: GoogleFonts.poppins(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.2,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'verification code',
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

                            RichText(
                              text: TextSpan(
                                text: 'A 6-digit OTP was sent to your WhatsApp\n',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white.withOpacity(0.6),
                                  height: 1.6,
                                ),
                                children: [
                                  TextSpan(
                                    text: '+91 ${widget.mobileNo}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.lightBlueAccent,
                                      height: 1.6,
                                    ),
                                  ),
                                ],
                              ),
                            ),


                          ],
                        ),
                      ),

                      // ── OTP Card (same structure as _LoginCard) ──
                      Padding(
                        padding: EdgeInsets.only(top: 68.sp),
                        child: Column(
                          children: [
                            _OTPCard(
                              otpControllers: _otpControllers,
                              focusNodes: _focusNodes,
                              isLoading: _isLoading,
                              onVerify: _verifyOTP,
                              onOTPChanged: _onOTPChanged,
                              onKeyEvent: _handleKeyEvent,
                              secondsRemaining: _secondsRemaining,
                              canResend: _canResend,
                              onResend: _resendOTP,
                              onChangeNumber: () => Navigator.of(context).pop(),
                            ),

                            Padding(
                              padding:
                              EdgeInsets.symmetric(horizontal: 40.sp),
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  text:
                                  'By using your phone number you accept our ',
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
                    ],
                  ),
                ),
              ),

              // ── Footer pinned at bottom (same as LoginScreen) ──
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

// ── OTP Card widget (mirrors _LoginCard structure exactly) ──────────────────
class _OTPCard extends StatelessWidget {
  final List<TextEditingController> otpControllers;
  final List<FocusNode> focusNodes;
  final bool isLoading;
  final VoidCallback onVerify;
  final Function(int, String) onOTPChanged;
  final KeyEventResult Function(int, KeyEvent) onKeyEvent;
  final int secondsRemaining;
  final bool canResend;
  final VoidCallback onResend;
  final VoidCallback onChangeNumber;

  const _OTPCard({
    required this.otpControllers,
    required this.focusNodes,
    required this.isLoading,
    required this.onVerify,
    required this.onOTPChanged,
    required this.onKeyEvent,
    required this.secondsRemaining,
    required this.canResend,
    required this.onResend,
    required this.onChangeNumber,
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
              // ── Top curved banner with logo (identical to _LoginCard) ──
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

              // ── Card content ──────────────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(24.sp, 0.sp, 24.sp, 24.sp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // App name + subtitle (same as _LoginCard)
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'FixMyClass', // Replace with AppStrings.appName if imported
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
                      'ENTER OTP',
                      style: GoogleFonts.dmSans(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade500,
                        letterSpacing: 1.0,
                      ),
                    ),
                    SizedBox(height: 16.sp),

                    // ── 6 OTP boxes ──────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        return SizedBox(
                          width: 40.sp,
                          child: KeyboardListener(
                            focusNode: FocusNode(),
                            onKeyEvent: (event) =>
                                onKeyEvent(index, event),
                            child: TextField(
                              controller: otpControllers[index],
                              focusNode: focusNodes[index],
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(1),
                              ],
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF8F9FF),
                                contentPadding:
                                EdgeInsets.symmetric(vertical: 14.sp),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14.sp),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFE0E7FF), width: 1.5),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14.sp),
                                  borderSide: const BorderSide(
                                      color: Color(0xFF2563EB), width: 1.8),
                                ),
                              ),
                              onChanged: (value) => onOTPChanged(index, value),
                            ),
                          ),
                        );
                      }),
                    ),

                    SizedBox(height: 16.sp),

                    // Resend row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!canResend)
                          Text(
                            'Resend OTP in ${secondsRemaining}s',
                            style: GoogleFonts.dmSans(
                              fontSize: 11.sp,
                              color: Colors.grey.shade500,
                            ),
                          )
                        else
                          GestureDetector(
                            onTap: onResend,
                            child: Text(
                              'Resend OTP',
                              style: GoogleFonts.dmSans(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        SizedBox(width: 12.sp),
                        Text('•',
                            style:
                            TextStyle(color: Colors.grey.shade400)),
                        SizedBox(width: 12.sp),
                        GestureDetector(
                          onTap: onChangeNumber,
                          child: Text(
                            'Change number',
                            style: GoogleFonts.dmSans(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 28.sp),

                    // ── Verify OTP Button (identical gradient + shape as login) ──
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
                          onPressed: isLoading ? null : onVerify,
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
                                'Verify OTP',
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

// ── Same WavePainter as LoginScreen ────────────────────────────────────────
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
          size.width / 2, -size.height * 0.6, size.width, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => false;
}