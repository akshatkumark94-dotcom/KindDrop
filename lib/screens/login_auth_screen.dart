import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'ngo_login_screen.dart';

class LoginAuthScreen extends StatefulWidget {
  const LoginAuthScreen({super.key});

  @override
  State<LoginAuthScreen> createState() => _LoginAuthScreenState();
}

class _LoginAuthScreenState extends State<LoginAuthScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _otpControllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  final Color primaryColor = const Color(0xFF146D40);
  final Color onSurfaceColor = const Color(0xFF2D3432);
  final Color onSurfaceVariantColor = const Color(0xFF59615F);
  final Color textFieldBg = const Color(0xFFF1F4F2);

  bool _isVerifying = false;
  bool _isSending = false;
  bool _codeSent = false;
  String _selectedCountryCode = '+1';

  @override
  void dispose() {
    _phoneController.dispose();
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _sendCode() async {
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty) {
      _showMessage('Please enter your phone number');
      return;
    }

    setState(() => _isSending = true);
    try {
      await AuthService().sendOtp(
        '$_selectedCountryCode$phone',
        onCodeSent: (_) {
          if (!mounted) return;
          setState(() => _codeSent = true);
          _showMessage('Code sent');
          _focusNodes.first.requestFocus();
        },
        onFailed: (e) => _showMessage('Could not send the code: ${e.message ?? e.code}'),
      );
    } catch (e) {
      debugPrint('Sending the code failed: $e');
      _showMessage('Could not send the code. Please try again.');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _handleLogin() async {
    if (!_codeSent) {
      _showMessage('Please send a code to your phone first');
      return;
    }
    final otp = _otpControllers.map((e) => e.text).join();
    if (otp.length < 6) {
      _showMessage('Please enter the 6-digit code');
      return;
    }

    setState(() => _isVerifying = true);
    try {
      await AuthService().verifyOtp(otp);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Login failed: $e');
      _showMessage('That code did not work. Please try again.');
      for (final controller in _otpControllers) {
        controller.clear();
      }
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: onSurfaceVariantColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'KindDrop',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text(
              'Welcome Back',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: onSurfaceColor,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Enter your phone number to continue with your donation.',
              style: TextStyle(
                color: onSurfaceVariantColor,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const NGOLoginScreen()),
                  );
                },
                child: Text(
                  'NGO Login',
                  style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 48),

            // Phone Input Field
            Container(
              height: 64,
              decoration: BoxDecoration(
                color: textFieldBg,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 24),
                  DropdownButton<String>(
                    value: _selectedCountryCode,
                    underline: const SizedBox(),
                    icon: Icon(Icons.keyboard_arrow_down, color: onSurfaceVariantColor, size: 20),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCountryCode = newValue!;
                      });
                    },
                    items: <String>['+1', '+91', '+44', '+61']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value, style: TextStyle(color: onSurfaceColor, fontWeight: FontWeight.w500)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(width: 8),
                  VerticalDivider(
                    color: Colors.grey.withValues(alpha: 0.3),
                    indent: 16,
                    endIndent: 16,
                    thickness: 1,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: '(555) 123-4567',
                        hintStyle: TextStyle(color: onSurfaceVariantColor.withValues(alpha: 0.5)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            Center(
              child: Text(
                'Enter 6-digit verification code',
                style: TextStyle(
                  color: onSurfaceColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // OTP Input Boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) => _buildOtpBox(index)),
            ),

            const SizedBox(height: 24),
            Center(
              child: TextButton(
                onPressed: _isSending ? null : _sendCode,
                child: Text(
                  _isSending ? 'Sending...' : (_codeSent ? 'Resend Code' : 'Send Code'),
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
            // Verify & Login Button
            SizedBox(
              width: double.infinity,
              height: 64,
              child: ElevatedButton(
                onPressed: _isVerifying ? null : _handleLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  elevation: 0,
                ),
                child: _isVerifying
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Verify & Login',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, size: 20),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 80),
            // Footer
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('New to KindDrop? ', style: TextStyle(color: onSurfaceVariantColor)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text(
                    'Create an account',
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpBox(int index) {
    return Container(
      width: 48,
      height: 60,
      decoration: BoxDecoration(
        color: textFieldBg,
        shape: BoxShape.circle,
        border: Border.all(
          color: _otpControllers[index].text.isNotEmpty ? primaryColor : Colors.transparent,
          width: 2,
        ),
      ),
      child: Center(
        child: TextField(
          controller: _otpControllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: onSurfaceColor,
          ),
          decoration: const InputDecoration(
            counterText: "",
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() {}); // To update border color
            if (value.length == 1 && index < 5) {
              _focusNodes[index + 1].requestFocus();
            } else if (value.isEmpty && index > 0) {
              _focusNodes[index - 1].requestFocus();
            }
          },
        ),
      ),
    );
  }
}
