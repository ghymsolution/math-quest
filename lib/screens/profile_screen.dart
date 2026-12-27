import 'package:flutter/material.dart';

import '../widgets/adventure_background.dart';
import '../widgets/companion.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ملف التلميذ')),
      body: const AdventureBackground(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Companion(mood: Mood.think),
              SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: Icon(Icons.school),
                  title: Text('المستوى المتاح'),
                  subtitle: Text('السنة السادسة من التعليم الأساسي'),
                ),
              ),
              Card(
                child: ListTile(
                  leading: Icon(Icons.flag),
                  title: Text('التقدم'),
                  subtitle: Text('سيظهر هنا عندما تصبح الدروس جاهزة.'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
