class AppValidator {
  static String? password({
    String? value,
    required String name,
    String? newPassword,
  }) {
    if (value == null || value.isEmpty) {
      return "$name maydoni bo'sh qolishi mumkin emas";
    } else if (value.length < 8) {
      return "$name kamida 8 ta belgidan iborat bo'lishi kerak";
    } else if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return "$name kamida bitta katta harf bo'lishi kerak";
    } else if (!RegExp(r'[a-z]').hasMatch(value)) {
      return "$name kamida bitta kichik harf bo'lishi kerak";
    } else if (value != newPassword && newPassword != null) {
      return "Parollar mos kelmadi";
    } else {
      return null;
    }
  }

  static String? phone({String? value}) {
    if (value == null || value.isEmpty) {
      return "Telfon raqamni  maydoni bo'sh qolishi mumkin emas";
    } else {
      if (value.length == 9 && !value.startsWith("+998")) {
        return null;
      } else if (value.length == 13 && value.startsWith("+998")) {
        return null;
      } else {
        return "Telfon raqamni  maydoni notug'ri tuldirilgan";
      }
    }
  }

  static String? licensePlate({String? value}) {
    final raw = (value ?? '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
        .toUpperCase();

    if (value == null || raw.isEmpty) {
      return "Avtomobil davlat raqmi maydoni bo'sh qolishi mumkin emas";
    }  else if (!RegExp(r'^\d{2}').hasMatch(raw)) {
      return "Avtomobil davlat raqmi dastlabki 2 ta belgi raqam bo'lishi kerak";
    } else {
      return null;
    }
  }

  static String? branchName({String? value}) {
    if (value == null || value.isEmpty) {
      return "Filial nomi maydoni bo'sh qolishi mumkin emas";
    } else {
      if (value.length >= 3 && value.length < 25) {
        return null;
      } else if (value.length < 3) {
        return "Filial nomi kamida 3 ta belgidan iborat bo'lishi kerak";
      } else if (value.length > 25) {
        return "Filial nomi 25 belgidan ko'p bo'lshi mumkin emas";
      } else {
        return "Filial nomi maydoni notug'ri tuldirilgan";
      }
    }
  }

  static String? summa({String? value}) {
    if (value == null || value.isEmpty) {
      return "Pecha stavkasi maydoni bo'sh qolishi mumkin emas";
    } else if (value.length >= 4 &&
        value.length < 20 &&
        RegExp(r'^[0-9]+$').hasMatch(value)) {
      return null;
    } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
      return "Pecha stavkasi maydoni raqamdan iborat bo'lishi kerak";
    } else {
      return "Pecha stavkasi maydoni noto'g'ri to'ldirilgan";
    }
  }
  static String? driverName({String? value}) {
    if (value == null || value.trim().isEmpty) {
      return "Driver ismi bo'sh qolishi mumkin emas";
    } else if (!RegExp(r"^[a-zA-ZА-Яа-яЁёЎўҚқҒғҲҳ0-9\s'-]+$")
        .hasMatch(value.trim())) {
      return "Driver ismini to'g'ri kiriting";
    } else if (value.trim().isEmpty || value.trim().length > 50) {
      return "Driver ismi 1 dan 50 tagacha belgi bo'lishi kerak";
    }

    return null;
  }
}
