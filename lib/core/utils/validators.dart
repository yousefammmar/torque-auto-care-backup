// Yousef (Task 1) | Screens 2, 20–21 | Widgets pp. 12–13, 31–32 | Validate email, password length, phone and required fields. | Shared with Joanne

import '../../models/address.dart';

//_________________________IMPORTS_________________________

class Validators
{
  //Email validation
  static String? email(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'Please enter your email';
    }

    final emailPattern = RegExp(
      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
    );

    if(!emailPattern.hasMatch(value.trim()))
    {
      return 'Please enter a valid email address';
    }

    return null;
  }

  //Sign in password validation
  static String? password(String? value)
  {
    if(value == null || value.isEmpty)
    {
      return 'Please enter your password';
    }

    return null;
  }

  //Sign up password validation
  static String? newPassword(String? value)
  {
    if(value == null || value.isEmpty)
    {
      return 'Please enter your password';
    }

    if(value.length < 8)
    {
      return 'Password must be at least 8 characters';
    }

    return null;
  }

  //Full name validation
  static String? fullName(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'Please enter your full name';
    }

    if(value.trim().length < 3)
    {
      return 'Please enter a valid name';
    }

    return null;
  }

  //Jordanian mobile number validation
  static String? phone(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'Please enter your phone number';
    }

    final phonePattern = RegExp(
      r'^(?:\+962|0)?7[789][0-9]{7}$',
    );

    if(!phonePattern.hasMatch(value.trim()))
    {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  //Vehicle year validation
  static String? year(String? value)
  {
    final year = int.tryParse(value?.trim() ?? '');

    if(year == null || year < 1886 || year > DateTime.now().year + 1)
    {
      return 'Enter a valid year';
    }

    return null;
  }

  //Street and area validation
  //Example: Rainbow Street, Jabal Amman
  static String? streetAndArea(String? value)
  {
    final address = Address.fromInput(house: '', street: value ?? '');

    if(address.street.isEmpty || address.area.isEmpty)
    {
      return 'Add the area after a comma';
    }

    return null;
  }

  // الفايربيس ما بقبل الطلب اذا المنطقة فاضية
  // عشان هيك بنطلبها من الكستمر قبل ما نبعث الطلب

  //Required field validation
  static String? requiredField(String? value)
  {
    if(value == null || value.trim().isEmpty)
    {
      return 'This field is required';
    }

    return null;
  }
}