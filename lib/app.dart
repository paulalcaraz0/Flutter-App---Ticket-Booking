import 'package:flutter/material.dart';
import 'screens/event_registration_home.dart'; // Import the enhanced home screen

class EventRegistrationApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Event Registration',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        primaryColor: Colors.purple,
        fontFamily: 'Roboto',
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      darkTheme: ThemeData.dark().copyWith(
        primaryColor: Colors.purpleAccent,
        cardColor: Colors.grey[800],
        scaffoldBackgroundColor: Colors.black87,
      ),
      home: EventRegistrationHome(), // This connects to the enhanced home screen
      debugShowCheckedModeBanner: false,
    );
  }
}