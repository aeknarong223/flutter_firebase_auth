import 'package:flutter/material.dart';
import '../service/auth_service.dart';
import 'dart:async';
import 'phone_login_screen.dart';

const kLoginStyle = TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.bold,
  color: Colors.red,
);

const kOrStyle = TextStyle(
  fontSize: 16,
  color: Colors.orange,
);

const kErrorMessage = TextStyle(
  fontSize: 16,
  color: Colors.red,
);

class LoginScreen extends StatefulWidget {
  final AuthService auth;
  LoginScreen({required this.auth});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  bool _isRegister = false;
  bool _isShowingPassword = true;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late StreamController<String> errorController;
  late Stream<String> errorStream;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    errorController = StreamController<String>.broadcast();
    errorStream = errorController.stream;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    errorController.close();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildErrorText(),
              _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return _isLoading
      ? Center(child: CircularProgressIndicator())
      : Column(
        children: [
          Container(
            child: Text(
              _isRegister ? 'Register' : 'Login',
            ),
          ),
          SizedBox(height: 15),
          _buildEmailLoginForm(),
          _buildAnnonymous(),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PhoneLoginScreen(auth: widget.auth),
                ),
              );
            },
            child: Text('เข้าสู่ระบบด้วยเบอร์โทร'),
          ),
          SizedBox(height: 10),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                _isLoading = true;
              });
              try {
                await widget.auth.signInWithGoogle();
              } catch (e) {
                errorController.add(e.toString());
              }
              setState(() {
                _isLoading = false;
              });
            },
            child: Text('เข้าสู่ระบบด้วย Google'),
          ),
        ],
      );
  }

  Widget _buildErrorText() {
    return StreamBuilder(
      stream: errorStream,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Center(
            child: Padding(padding: const EdgeInsets.all(20.0), child: Text(snapshot.data!, style: kErrorMessage),),
          );
        }
        return Container();
      },
    );
  }

  Widget _buildEmailLoginForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
              keyboardType: TextInputType.emailAddress,
              onChanged: (value) {
                errorController.add("");
              }
            ),
            Stack(
              children: [
                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(labelText: 'Password'),
                  keyboardType: TextInputType.text,
                  obscureText: _isShowingPassword,
                  onChanged: (value) {
                    errorController.add("");
                  },
                ),
                Positioned(
                  top: 25,
                  right: 0,
                  child: GestureDetector(
                    child: _isShowingPassword
                      ? Icon(Icons.visibility_off, color: Colors.grey)
                      : Icon(Icons.remove_red_eye, color: Colors.grey),
                    onTap: () {
                      setState(() {
                        _isShowingPassword = !_isShowingPassword;
                      });
                    },
                  ),
                )
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: _isRegister, 
                  onChanged: (newvalue) {
                    setState(() {
                      _isRegister = newvalue!;
                    });
                }),
                Text(_isRegister ? 'เคลียร์เพื่อเข้าสู่ระบบ' : 'ต้องการลงทะเบียน')
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    setState(() {
                      _isLoading = true;
                    });
                    if (_isRegister) {
                      try { 
                        await widget.auth.createUserWithEmail(_emailController.text, _passwordController.text);
                      } catch (e) {
                        errorController.add(getErrorMessage(e.toString()));
                      }
                    } else {
                      try {
                        await widget.auth.loginWithEmail(_emailController.text, _passwordController.text);
                      } catch (e) {
                        errorController.add(getErrorMessage(e.toString()));
                      }
                    }
                    setState(() {
                      _isLoading = false;
                    });
                  },
                  child: Text(_isRegister ? 'ลงทะเบียน' : 'เข้าสู่ระบบ'),
                )
              ],
            ),
            SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                _emailController.clear();
                _passwordController.clear();
                errorController.add("");
              },
              child: Text('Clear'),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAnnonymous() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'หรือ',
            style: kOrStyle,
            textAlign: TextAlign.center,
          ),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                _isLoading = true;
              });
              await widget.auth.login();
              setState(() {
                _isLoading = false;
              });
            },
            child: Text('Login Annonymous'),
          )
        ],
      ),
    );
  }

  String getErrorMessage(String errorText) {
    List<String> result = errorText.split("]");
    return result.last;
  }
  
}