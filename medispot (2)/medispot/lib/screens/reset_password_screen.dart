import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';

class ResetPasswordScreen extends StatefulWidget {
  @override
  _ResetPasswordScreenState createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  String _message = '';
  bool _isLoading = false;

  Future<void> _resetPassword() async {
    String email = _emailController.text.trim();
    String oldPassword = _oldPasswordController.text.trim();
    String newPassword = _newPasswordController.text.trim();

    if (email.isEmpty || oldPassword.isEmpty || newPassword.isEmpty) {
      setState(() {
        _message = tr("error_fill_all_fields");
      });
      return;
    }

    if (newPassword.length < 6) {
      setState(() {
        _message = tr("error_weak_password");
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = "";
    });

    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: oldPassword,
      );

      User? user = userCredential.user;
      if (user != null) {
        await user.updatePassword(newPassword);

        setState(() {
          _message = tr("password_updated_successfully");
        });

        // يمكنك إضافة تأخير قبل العودة إلى صفحة تسجيل الدخول
        await Future.delayed(Duration(seconds: 2));
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        _message = tr("error_wrong_password");
      } else if (e.code == 'user-not-found') {
        _message = tr("error_user_not_found");
      } else if (e.code == 'network-request-failed') {
        _message = tr("error_network");
      } else {
        _message = tr("error_reset_password_failed");
      }
    } catch (e) {
      _message = tr("error_unexpected");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr("reset_password")),
        backgroundColor: Color(0xFF7E57C2),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: tr("email"),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 20),
              TextField(
                controller: _oldPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: tr("old_password"),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: _newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: tr("new_password"),
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              SizedBox(height: 20),
              if (_message.isNotEmpty)
                Text(
                  _message,
                  style: TextStyle(
                    color:
                        _message.contains(tr("password_updated_successfully"))
                            ? Colors.green
                            : Colors.red,
                  ),
                ),
              SizedBox(height: 20),
              _isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _resetPassword,
                      child: Text(tr("reset_password")),
                      style: ElevatedButton.styleFrom(
                        padding:
                            EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
