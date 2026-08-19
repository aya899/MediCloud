import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constant.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      //this is used for widgets like (FloatingActionButton, NavigationBar)
      //to take the primary color we added from the theme
      useMaterial3: true,

      //initialize the background color for the app
      scaffoldBackgroundColor: kBackgroundColor,

      //initialize the text theme with the google sans font for the whole application
      textTheme: GoogleFonts.openSansTextTheme(),

      //initialize the colors for the theme of the application
      colorScheme: ColorScheme.fromSeed(
        seedColor: kPrimaryColor,
        primary: kPrimaryColor,
        secondary: kSecondaryColor,
        surface: kBackgroundColor,
      ),
    );
  }
}

abstract class AppDecorations {
  // --- The Tactical Hack 😂 ---
  // توحيد كل المتغيرات القديمة لنفس القيمة عشان الـ UI ميبوظش
  static final borderRadius10 = BorderRadius.circular(16);
  static final borderRadius12 = BorderRadius.circular(16);
  static final borderRadius14 = BorderRadius.circular(16);
  static final borderRadius16 = BorderRadius.circular(16);
  
  // الحاجات الكبيرة (لو عايز تخليها كلها 16 برضه براحتك، بس يفضل للكبير 25)
  static final borderRadius20 = BorderRadius.circular(25);
  static final borderRadius25 = BorderRadius.circular(25);
  static final borderRadius28 = BorderRadius.circular(25);
  static final borderRadius30 = BorderRadius.circular(25);

  // Shadow موحد للكروت عشان يدي عمق خفيف
  static const defaultShadow = BoxShadow(
    color: Color(0x0D000000), 
    blurRadius: 15,
    offset: Offset(0, 5),
  );

  static const bottomBarShadow = BoxShadow(
    color: Color(0x0D000000),
    blurRadius: 15,
    offset: Offset(0, -5),
  );
}
