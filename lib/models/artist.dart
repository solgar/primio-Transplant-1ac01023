class Artist {
  final String id;
  final String name;
  final String imageUrl;
  final String bio;
  final bool isAiCreator;
  final int followerCount;
  final List<String> genres;

  const Artist({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.bio = '',
    this.isAiCreator = false,
    this.followerCount = 0,
    this.genres = const [],
  });
}
