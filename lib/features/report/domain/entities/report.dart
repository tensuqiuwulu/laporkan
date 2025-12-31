class Report {
  final int? id;
  final String title;
  final String description;
  final String category;
  final String imagePath;
  final double latitude;
  final double longitude;
  final String address; // Added for Reverse Geocoding result
  final String createdAt;

  Report({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.createdAt,
  });
}
