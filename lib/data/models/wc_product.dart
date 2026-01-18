class WcProduct {
  final int id;
  final String name;
  final String description;
  final String shortDescription;
  final String price;
  final String regularPrice;
  final String salePrice;
  final bool onSale;
  final List<WcProductImage> images;
  final List<WcProductCategory> categories;
  final List<WcProductTag> tags;
  final String permalink;

  WcProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.shortDescription,
    required this.price,
    required this.regularPrice,
    required this.salePrice,
    required this.onSale,
    required this.images,
    required this.categories,
    required this.tags,
    required this.permalink,
  });

  factory WcProduct.fromJson(Map<String, dynamic> json) {
    return WcProduct(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      shortDescription: json['short_description'],
      price: json['price'],
      regularPrice: json['regular_price'],
      salePrice: json['sale_price'],
      onSale: json['on_sale'],
      images: (json['images'] as List<dynamic>)
          .map((e) => WcProductImage.fromJson(e))
          .toList(),
      categories: (json['categories'] as List<dynamic>)
          .map((e) => WcProductCategory.fromJson(e))
          .toList(),
      tags: (json['tags'] as List<dynamic>)
          .map((e) => WcProductTag.fromJson(e))
          .toList(),
      permalink: json['permalink'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'short_description': shortDescription,
      'price': price,
      'regular_price': regularPrice,
      'sale_price': salePrice,
      'on_sale': onSale,
      'images': images.map((e) => e.toJson()).toList(),
      'categories': categories.map((e) => e.toJson()).toList(),
      'tags': tags.map((e) => e.toJson()).toList(),
      'permalink': permalink,
    };
  }
}

class WcProductImage {
  final int id;
  final String src;
  final String name;
  final String alt;

  WcProductImage({
    required this.id,
    required this.src,
    required this.name,
    required this.alt,
  });

  factory WcProductImage.fromJson(Map<String, dynamic> json) {
    return WcProductImage(
      id: json['id'],
      src: json['src'],
      name: json['name'],
      alt: json['alt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'src': src, 'name': name, 'alt': alt};
  }
}

class WcProductCategory {
  final int id;
  final String name;
  final String slug;

  WcProductCategory({required this.id, required this.name, required this.slug});

  factory WcProductCategory.fromJson(Map<String, dynamic> json) {
    return WcProductCategory(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'slug': slug};
  }
}

class WcProductTag {
  final int id;
  final String name;
  final String slug;

  WcProductTag({required this.id, required this.name, required this.slug});

  factory WcProductTag.fromJson(Map<String, dynamic> json) {
    return WcProductTag(id: json['id'], name: json['name'], slug: json['slug']);
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'slug': slug};
  }
}
