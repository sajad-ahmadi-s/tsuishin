bool validRegistration(String name, String email, String password) =>
    name.trim().isNotEmpty &&
    name.trim().runes.length <= 80 &&
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim()) &&
    password.runes.length >= 8;
