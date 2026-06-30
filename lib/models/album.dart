enum AlbumType { single, ep, album }

class Album {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String artUrl;
  final AlbumType type;
  final int year;
  final String genre;
  final List<String> trackIds;
  final String credits;
  final bool isExplicit;

  const Album({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    required this.artUrl,
    required this.type,
    required this.year,
    required this.genre,
    this.trackIds = const [],
    this.credits = '',
    this.isExplicit = false,
  });

  String get typeLabel {
    switch (type) {
      case AlbumType.single:
        return 'Single';
      case AlbumType.ep:
        return 'EP';
      case AlbumType.album:
        return 'Album';
    }
  }
}
