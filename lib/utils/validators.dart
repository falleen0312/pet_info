String? validateEmail(String? v) {
  final value = (v ?? '').trim();
  if (value.isEmpty) return 'Please enter your email';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  return ok ? null : 'Enter a valid email, e.g. name@example.com';
}
