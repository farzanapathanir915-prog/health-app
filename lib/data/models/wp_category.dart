class WpCategory {
  final int id;
  final String name;
  final String slug;
  final String description;
  final int parent;
  final int count;

  WpCategory({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.parent,
    required this.count,
  });

  factory WpCategory.fromJson(Map<String, dynamic> json) {
    return WpCategory(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      description: json['description'],
      parent: json['parent'],
      count: json['count'],
    );
  }
}
