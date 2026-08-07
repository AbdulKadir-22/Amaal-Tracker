import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/enums/app_language.dart';

/// Provider for managing active application language
final languageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.english);
