enum Gender {
  male,
  female;

  String get value {
    switch (this) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
    }
  }

  static Gender? fromString(String? val) {
    if (val == null) return null;
    final lower = val.trim().toLowerCase();
    if (lower == 'male') return Gender.male;
    if (lower == 'female') return Gender.female;
    return null;
  }
}
