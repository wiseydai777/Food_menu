/// Shopping item entity
/// Represents a single item in the shopping list
class ShoppingItem {
  final String id;
  final String name;
  final bool isChecked;
  final String? recipeId;
  final String? recipeName;
  final String category;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.isChecked = false,
    this.recipeId,
    this.recipeName,
    this.category = 'Other',
  });

  ShoppingItem copyWith({
    String? id,
    String? name,
    bool? isChecked,
    String? recipeId,
    String? recipeName,
    String? category,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      isChecked: isChecked ?? this.isChecked,
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isChecked': isChecked,
      if (recipeId != null) 'recipeId': recipeId,
      if (recipeName != null) 'recipeName': recipeName,
      'category': category,
    };
  }

  factory ShoppingItem.fromJson(Map<String, dynamic> json) {
    return ShoppingItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      isChecked: json['isChecked'] as bool? ?? false,
      recipeId: json['recipeId'] as String?,
      recipeName: json['recipeName'] as String?,
      category: json['category'] as String? ?? 'Other',
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShoppingItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}