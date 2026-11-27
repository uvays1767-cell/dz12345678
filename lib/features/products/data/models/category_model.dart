import '../../../../core/base/base_model.dart';
import '../../../../core/extensions/string_extensions.dart';
import '../../domain/entities/product_category.dart';

class CategoryModel extends BaseModel<ProductCategory> {
  const CategoryModel({required this.slug, required this.name});

  final String slug;
  final String name;

  /// dummyjson отдаёт либо строки ("beauty"), либо объекты {slug, name, url}.
  factory CategoryModel.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      final slug = json['slug'] as String;
      return CategoryModel(slug: slug, name: json['name'] as String? ?? slug.capitalized);
    }
    final slug = json.toString();
    return CategoryModel(slug: slug, name: slug.capitalized);
  }

  @override
  ProductCategory toEntity() => ProductCategory(slug: slug, name: name);
}
