import 'package:flutter/material.dart';
import 'otp_screen.dart'; // Make sure you have this import

//-///////////////////////////////////////////////////////////////////////////
// Sign Up Screen Code (Hardcoded Version)
//-///////////////////////////////////////////////////////////////////////////

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _isCertified = false;
  final TextEditingController _mobileController = TextEditingController();

  // Button is now enabled only based on the age certification checkbox
  bool get _isButtonEnabled => _isCertified;

  @override
  void initState() {
    super.initState();
    // Pre-fill the text field with our hardcoded test number
    _mobileController.text = '1234567890';
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  // This function now just navigates directly to the OTP screen
  void _handleContinue() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OTPScreen(
          // Pass dummy data to the next screen
          verificationId: 'test-verification-id',
          phoneNumber: '+911234567890',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Login/Register',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              'Let\'s get you started',
              style: TextStyle(fontSize: 14, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 20.0),
              padding: const EdgeInsets.all(24.0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.0),
                  topRight: Radius.circular(24.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mobile number',
                    style: TextStyle(color: Colors.black54, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _mobileController,
                    readOnly: true, // Make the field non-editable
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: const InputDecoration(
                      prefixText: '+91 | ',
                      prefixStyle: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                      counterText: "", // Hides the character counter
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue, width: 2.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black26, width: 1.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Checkbox(
                        value: _isCertified,
                        onChanged: (bool? value) {
                          setState(() {
                            _isCertified = value ?? false;
                          });
                        },
                        activeColor: Colors.blue,
                        side: WidgetStateBorderSide.resolveWith(
                              (Set<WidgetState> states) {
                            if (states.contains(MaterialState.selected)) {
                              // Border when the checkbox is checked
                              // You might want this to be your activeColor or a specific color for the checked border
                              return const BorderSide(color: Colors.blue, width: 2);
                            }
                            // Border when the checkbox is UNCHECKED
                            return BorderSide(color: Colors.grey.shade600, width: 2); // Or Colors.grey, Colors.grey.shade700 etc.
                          },
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'I certify that I am above 18 years',
                          style: TextStyle(color: Colors.black87, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isButtonEnabled ? Colors.blue : Colors.grey[300],
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    // Call the new function from the button
                    onPressed: _isButtonEnabled ? _handleContinue : null,
                    child: Text(
                      'CONTINUE',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _isButtonEnabled ? Colors.white : Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'By continuing, I agree to Fantasy5\'s T&C.',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: (){},
                        child: const Text(
                          'Have an Invite Code?',
                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(height: 20, width: 1, color: Colors.grey[300]),
                      TextButton(
                        onPressed: (){},
                        child: const Text(
                          'Other login options',
                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}