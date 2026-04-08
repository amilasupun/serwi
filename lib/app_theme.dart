import 'package:flutter/material.dart';

const kBlack = Color(0xFF000000);
const kGrey = Color(0xFF9E9E9E);
const kWhite = Color(0xFFFFFFFF);
const kDark = Color(0xFF1A1A1A);

final ThemeData serwiTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: kWhite,
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: kBlack,
    onPrimary: kWhite,
    secondary: kGrey,
    onSecondary: kWhite,
    error: Colors.red,
    onError: kWhite,
    surface: kWhite,
    onSurface: kBlack,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: kBlack,
    foregroundColor: kWhite,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: kWhite,
      fontSize: 20,
      fontWeight: FontWeight.bold,
      letterSpacing: 1.2,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kBlack,
      foregroundColor: kWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: kBlack,
      side: const BorderSide(color: kBlack),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(vertical: 14),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: kGrey),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: kBlack, width: 2),
    ),
    labelStyle: const TextStyle(color: kGrey),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
  ),
  cardTheme: CardThemeData(
    color: kWhite,
    elevation: 2,
    shadowColor: Colors.black12,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: Color(0xFFEEEEEE)),
    ),
    margin: const EdgeInsets.only(bottom: 12),
  ),
  tabBarTheme: const TabBarThemeData(
    labelColor: kWhite,
    unselectedLabelColor: kGrey,
    indicatorColor: kWhite,
    indicatorSize: TabBarIndicatorSize.tab,
    labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
    unselectedLabelStyle: TextStyle(fontSize: 13),
  ),
  dividerTheme: const DividerThemeData(color: Color(0xFFEEEEEE), thickness: 1),
  snackBarTheme: const SnackBarThemeData(
    backgroundColor: kDark,
    contentTextStyle: TextStyle(color: kWhite),
  ),
);

class TeamFooter extends StatelessWidget {
  const TeamFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: kBlack,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: const Text(
        'SERWI  ·  Team 63  ·  PUSL2023',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: kGrey,
          fontSize: 11,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
