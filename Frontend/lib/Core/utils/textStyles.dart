import 'package:flutter/material.dart';

//All the text styles used in the app are defined here as 
//static constants for easy access and consistency throughout the app.

abstract class Styles {
  // 1- 20, bold
  static const textStyle20Bold = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold, // W700
  );

  // 2- 12, regular
  static const textStyle12 = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );

  // 3- 36, bold
  static const textStyle36Bold = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
  );

  // 4- 16, regular
  static const textStyle16 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  // 5- 18, regular
  static const textStyle18 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
  );

  // 6- 14, regular
  static const textStyle14 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  // 18- 14, bold
  static const textStyle14Bold = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  // 7- 18, bold
  static const textStyle18Bold = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  // 8- 16, semibold
  static const textStyle16SemiBold = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // 9- 24, bold
  static const textStyle24Bold = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  // 10- 22, bold
  static const textStyle22Bold = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );

  // 11- 24, regular
  static const textStyle24 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w400,
  );

  // 12- 18, medium
  static const textStyle18Medium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w500,
  );

  // 13- 16, medium
  static const textStyle16Medium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  // 14- 20, regular
  static const textStyle20 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w400,
  );

  // 15- 16, bold
  static const textStyle16Bold = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );
  
  // 16- 45, bold (For huge metrics like Heart Rate)
  static const textStyle45Bold = TextStyle(
    fontSize: 45,
    fontWeight: FontWeight.bold,
  );

  // 17- 10, bold (For small badges like notification count)
  static const textStyle10Bold = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.bold,
  );
}
