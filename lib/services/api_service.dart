import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  static const String baseUrl ='https://fozimart-backend.vercel.app/api';
  static String? token;

  // LOAD TOKEN
  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
  }

  // SAVE TOKEN
  static Future<void> saveToken(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', value);
    token = value;
  }

  // LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    token = null;
  }

  // HEADERS
  static Map<String, String> get headers {
    return {
      'Accept': 'application/json',
      if (token != null && token!.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // DETEKSI FORMAT GAMBAR
  static String detectImageExtension(List<int> bytes) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }

    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }

    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'webp';
    }

    return '';
  }

  static String getMimeType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'jpg':
        return 'image/jpeg';
      case 'webp':
        return 'image/webp';
      default:
        return 'application/octet-stream';
    }
  }

  // CREATE MULTIPART IMAGE
  static Future<http.MultipartFile?> createImageFile(
    XFile image,
  ) async {
    final bytes = await image.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception('File gambar kosong.');
    }

    final extension = detectImageExtension(bytes);

    if (extension.isEmpty) {
      throw Exception(
        'Format gambar tidak didukung. Gunakan JPG, JPEG, atau PNG.',
      );
    }

    return http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: 'fozimart_product.$extension',
      contentType: http.MediaType.parse(getMimeType(extension)),
    );
  }

  // REGISTER
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // LOGIN
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    final receivedToken = data['data']?['token'];

    if (response.statusCode == 200 && receivedToken != null) {
      await saveToken(receivedToken.toString());
    }

    return Map<String, dynamic>.from(data);
  }

  // GET PROFILE
  static Future<Map<String, dynamic>> getProfile() async {
    await loadToken();

    final response = await http.get(
      Uri.parse('$baseUrl/auth/profile'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // UPLOAD PROFILE PHOTO
  static Future<Map<String, dynamic>> updateProfilePhoto(
    XFile image,
  ) async {
    try {
      await loadToken();

      if (token == null || token!.isEmpty) {
        return {
          'success': false,
          'message': 'Token tidak ditemukan. Silakan login ulang.',
        };
      }

      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/auth/profile/photo'),
      );

      request.headers.addAll(headers);

      final file = await createImageFile(image);
      if (file != null) request.files.add(file);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return Map<String, dynamic>.from(jsonDecode(response.body));
    } catch (e) {
      return {
        'success': false,
        'message': 'Upload gagal: $e',
      };
    }
  }

  // GET ALL PRODUCTS
  static Future<Map<String, dynamic>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // GET PRODUCT DETAIL
  static Future<Map<String, dynamic>> getProductById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // CREATE PRODUCT
  static Future<Map<String, dynamic>> createProduct({
    required Map<String, String> fields,
    XFile? image,
  }) async {
    try {
      await loadToken();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/products'),
      );

      request.headers.addAll(headers);
      request.fields.addAll(fields);

      if (image != null) {
        final file = await createImageFile(image);
        if (file != null) request.files.add(file);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return Map<String, dynamic>.from(jsonDecode(response.body));
    } catch (e) {
      return {
        'success': false,
        'message': 'Upload produk gagal: $e',
      };
    }
  }

  // UPDATE PRODUCT
  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    required Map<String, String> fields,
    XFile? image,
  }) async {
    try {
      await loadToken();

      final request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/products/$id'),
      );

      request.headers.addAll(headers);
      request.fields.addAll(fields);

      if (image != null) {
        final file = await createImageFile(image);
        if (file != null) request.files.add(file);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return Map<String, dynamic>.from(jsonDecode(response.body));
    } catch (e) {
      return {
        'success': false,
        'message': 'Update produk gagal: $e',
      };
    }
  }

  // DELETE PRODUCT
  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    await loadToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // GET CATEGORIES
  static Future<Map<String, dynamic>> getCategories() async {
    try {
      await loadToken();

      final response = await http.get(
        Uri.parse('$baseUrl/categories'),
        headers: headers,
      );

      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return {
        'success': false,
        'message': 'Respons kategori dari server tidak valid.',
        'data': [],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal mengambil kategori: $e',
        'data': [],
      };
    }
  }

  // CREATE CATEGORY
  static Future<Map<String, dynamic>> createCategory({
    required String name,
    String? description,
  }) async {
    await loadToken();

    final response = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'description': description ?? '',
      }),
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // UPDATE CATEGORY
  static Future<Map<String, dynamic>> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    await loadToken();

    final response = await http.put(
      Uri.parse('$baseUrl/categories/$id'),
      headers: {
        ...headers,
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'description': description ?? '',
      }),
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // DELETE CATEGORY
  static Future<Map<String, dynamic>> deleteCategory(int id) async {
    await loadToken();

    final response = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // CHECKOUT / CREATE ORDER
  static Future<Map<String, dynamic>> createOrder({
    required String recipientName,
    required String phone,
    required String address,
    required List<Map<String, dynamic>> items,
  }) async {
    await loadToken();

    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'recipient_name': recipientName,
        'phone': phone,
        'address': address,
        'items': items,
      }),
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // GET MY ORDERS
  static Future<Map<String, dynamic>> getMyOrders() async {
    await loadToken();

    final response = await http.get(
      Uri.parse('$baseUrl/orders/my-orders'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // ADMIN: GET ALL ORDERS
  static Future<Map<String, dynamic>> getAllOrders() async {
    await loadToken();

    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // ADMIN: UPDATE ORDER STATUS
  static Future<Map<String, dynamic>> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    await loadToken();

    final response = await http.put(
      Uri.parse('$baseUrl/orders/$orderId/status'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty)
          'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'status': status,
      }),
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // GET ALL NOTIFICATIONS
  static Future<Map<String, dynamic>> getNotifications() async {
    await loadToken();

    final response = await http.get(
      Uri.parse('$baseUrl/notifications'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // GET UNREAD NOTIFICATION COUNT
  static Future<Map<String, dynamic>> getUnreadNotificationCount() async {
    await loadToken();

    final response = await http.get(
      Uri.parse('$baseUrl/notifications/unread-count'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // MARK ONE NOTIFICATION AS READ
  static Future<Map<String, dynamic>> markNotificationAsRead(
    int id,
  ) async {
    await loadToken();

    final response = await http.put(
      Uri.parse('$baseUrl/notifications/$id/read'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }

  // MARK ALL NOTIFICATIONS AS READ
  static Future<Map<String, dynamic>> markAllNotificationsAsRead() async {
    await loadToken();

    final response = await http.put(
      Uri.parse('$baseUrl/notifications/read-all'),
      headers: headers,
    );

    return Map<String, dynamic>.from(jsonDecode(response.body));
  }
}
