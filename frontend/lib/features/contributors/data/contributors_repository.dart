import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ContributorLink {
  final String type; // 'website', 'github', 'linkedin', etc.
  final String label;
  final String url;

  const ContributorLink({
    required this.type,
    required this.label,
    required this.url,
  });

  factory ContributorLink.fromJson(Map<String, dynamic> json) {
    return ContributorLink(
      type: json['type'] as String? ?? 'website',
      label: json['label'] as String? ?? '',
      url: json['url'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    'label': label,
    'url': url,
  };
}

class Contributor {
  final String id;
  final String name;
  final String role;
  final String roleIcon; // 'code', 'design', 'web'
  final String avatar;
  final String summary;
  final String about;
  final List<String> contributions;
  final List<ContributorLink> links;

  const Contributor({
    required this.id,
    required this.name,
    required this.role,
    this.roleIcon = 'code',
    required this.avatar,
    required this.summary,
    required this.about,
    required this.contributions,
    required this.links,
  });

  factory Contributor.fromJson(Map<String, dynamic> json) {
    return Contributor(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      roleIcon: json['roleIcon'] as String? ?? 'code',
      avatar: json['avatar'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      about: json['about'] as String? ?? '',
      contributions: (json['contributions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      links: (json['links'] as List<dynamic>?)
              ?.map((e) => ContributorLink.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'role': role,
    'roleIcon': roleIcon,
    'avatar': avatar,
    'summary': summary,
    'about': about,
    'contributions': contributions,
    'links': links.map((e) => e.toJson()).toList(),
  };
}

class ContributorsRepository {
  static const String jsonAssetPath = 'assets/data/contributors.json';

  Future<List<Contributor>> loadContributors() async {
    final jsonString = await rootBundle.loadString(jsonAssetPath);
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => Contributor.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final contributorsRepositoryProvider = Provider<ContributorsRepository>((ref) {
  return ContributorsRepository();
});

final contributorsProvider = FutureProvider<List<Contributor>>((ref) async {
  final repo = ref.watch(contributorsRepositoryProvider);
  return repo.loadContributors();
});

final contributorByIdProvider =
    Provider.family<Contributor?, String>((ref, id) {
  final asyncVal = ref.watch(contributorsProvider);
  return asyncVal.whenOrNull(
    data: (list) {
      try {
        return list.firstWhere((c) => c.id == id);
      } catch (_) {
        return null;
      }
    },
  );
});
