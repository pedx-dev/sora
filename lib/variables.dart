import 'package:flutter/cupertino.dart';

String api = "573c6ce83f1bd8846a9c2bbe86cd4688";
String city = "Arayat";
String weatherCondition = "Clear";
String temperature = "--";
String feels_like = "--";
String humidity = "--";
String windSpeed = "0.0";
String visibility = "0.0";

// --- REACTIVE VARIABLES ---
String tempUnit = "Celsius (°C)";
String windUnit = "m/s";
bool isCelsius = true;
bool isDarkMode = true; // Ito ang magda-drive ng theme switch
bool isDaytime = true;
Color iconColor = CupertinoColors.systemOrange;

List forecastData = [];
List<String> searchHistory = [
  "Manila",
  "Doha",
  "Tokyo",
  "New York",
  "London",
  "Paris",
  "Seoul",
  "Sydney",
  "Dubai",
  "Singapore",
  "Bangkok",
  "Berlin",
  "Rome",
  "Arayat",
  "Toronto",
  "Los Angeles",
  "Hong Kong",
  "Barcelona",
  "Amsterdam",
  "Moscow",
  "Rio de Janeiro",
  "Taipei",
  "Reykjavik",
  "Cairo",
  "Zürich",
  "Stockholm",
  "Istanbul",
  "Mumbai",
  "Vancouver",
  "Seoul",
  "Kyoto",
  "Cape Town",
  "Mexico City",
  "Cebu City",
  "Davao City",
  "Vatican City",
  "Prague",
  "Athens",
  "Vienna",
  "Oslo",
  "Helsinki"
];
List<Color> presetColors = [
  CupertinoColors.systemOrange,
  CupertinoColors.systemBlue,
  CupertinoColors.systemIndigo,
  CupertinoColors.systemPink,
  CupertinoColors.systemTeal,
];