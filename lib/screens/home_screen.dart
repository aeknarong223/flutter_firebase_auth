import 'package:flutter/material.dart';
import '../service/auth_service.dart';

const kHomeStyle = TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.bold,
  color: Colors.blue,
);

class HomeScreen extends StatelessWidget {
  final AuthService auth;
  HomeScreen({required this.auth});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Home'),
        actions: [
          TextButton(
            child: Icon(Icons.logout, color: Colors.red, size: 30),
            onPressed: () {
              auth.logout();
            },
          )
        ],
      ),
      body: Center(
        child: Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Home Page',
                style: kHomeStyle,
              ),
              SizedBox(height: 30),
              auth.currentUser != null ? Text('User ID: ${auth.currentUser!.uid}') : Text(''),
              SizedBox(height: 100)
            ],
          ),
        ),
      ),
    );
  }
}