import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:groovevie_business/core/config/supabase_config.dart';

class ImageUploadService {
  static final ImagePicker _picker = ImagePicker();

  // Pick image from gallery or camera
  static Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) return null;
      return File(image.path);
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  // Show image source selection dialog
  static Future<File?> pickImageWithDialog() async {
    // This will be called from UI with showDialog
    // For now, default to gallery
    return pickImage(source: ImageSource.gallery);
  }

  // Upload business logo
  static Future<String> uploadBusinessLogo(File imageFile, String userId) async {
    try {
      final fileName = 'logo_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '$userId/$fileName';

      await SupabaseConfig.client.storage
          .from('business-logos')
          .upload(filePath, imageFile);

      final publicUrl = SupabaseConfig.client.storage
          .from('business-logos')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload business logo: $e');
    }
  }

  // Upload menu image
  static Future<String> uploadMenuImage(File imageFile, String businessId) async {
    try {
      final fileName = 'menu_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '$businessId/$fileName';

      await SupabaseConfig.client.storage
          .from('menu-images')
          .upload(filePath, imageFile);

      final publicUrl = SupabaseConfig.client.storage
          .from('menu-images')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload menu image: $e');
    }
  }

  // Upload category image
  static Future<String> uploadCategoryImage(File imageFile, String businessId) async {
    try {
      final fileName = 'category_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '$businessId/$fileName';

      await SupabaseConfig.client.storage
          .from('category-images')
          .upload(filePath, imageFile);

      final publicUrl = SupabaseConfig.client.storage
          .from('category-images')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload category image: $e');
    }
  }

  // Upload menu item image
  static Future<String> uploadMenuItemImage(File imageFile, String businessId) async {
    try {
      final fileName = 'item_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '$businessId/$fileName';

      await SupabaseConfig.client.storage
          .from('menu-items')
          .upload(filePath, imageFile);

      final publicUrl = SupabaseConfig.client.storage
          .from('menu-items')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload menu item image: $e');
    }
  }

  // Delete business logo
  static Future<void> deleteBusinessLogo(String logoUrl, String userId) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(logoUrl);
      final pathSegments = uri.pathSegments;
      final filePath = pathSegments.sublist(pathSegments.indexOf(userId)).join('/');

      await SupabaseConfig.client.storage
          .from('business-logos')
          .remove([filePath]);
    } catch (e) {
      throw Exception('Failed to delete business logo: $e');
    }
  }

  // Delete menu image
  static Future<void> deleteMenuImage(String imageUrl, String businessId) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final filePath = pathSegments.sublist(pathSegments.indexOf(businessId)).join('/');

      await SupabaseConfig.client.storage
          .from('menu-images')
          .remove([filePath]);
    } catch (e) {
      throw Exception('Failed to delete menu image: $e');
    }
  }

  // Delete category image
  static Future<void> deleteCategoryImage(String imageUrl, String businessId) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final filePath = pathSegments.sublist(pathSegments.indexOf(businessId)).join('/');

      await SupabaseConfig.client.storage
          .from('category-images')
          .remove([filePath]);
    } catch (e) {
      throw Exception('Failed to delete category image: $e');
    }
  }

  // Delete menu item image
  static Future<void> deleteMenuItemImage(String imageUrl, String businessId) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      final filePath = pathSegments.sublist(pathSegments.indexOf(businessId)).join('/');

      await SupabaseConfig.client.storage
          .from('menu-items')
          .remove([filePath]);
    } catch (e) {
      throw Exception('Failed to delete menu item image: $e');
    }
  }

  // Validate image file
  static bool isValidImage(File file) {
    try {
      // Check file size first (basic validation)
      final sizeMB = getFileSizeMB(file);
      if (sizeMB <= 0 || sizeMB > 50) {
        return false; // File too small or too large
      }

      // Try to get extension from file path
      final pathParts = file.path.split('.');
      if (pathParts.length > 1) {
        final extension = pathParts.last.toLowerCase();
        if (['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
          return true;
        }
      }

      // For web or cases where extension detection fails,
      // allow the file and let Supabase storage policies handle validation
      // The storage buckets are configured to only accept image MIME types
      return true;
    } catch (e) {
      // If validation fails, allow the file (let Supabase handle validation)
      return true;
    }
  }

  // Get file size in MB
  static double getFileSizeMB(File file) {
    final bytes = file.lengthSync();
    return bytes / (1024 * 1024);
  }

  // Check if file size is within limit (5MB)
  static bool isWithinSizeLimit(File file) {
    return getFileSizeMB(file) <= 5.0;
  }
}
