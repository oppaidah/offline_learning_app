import 'dart:convert';
import 'package:http/http.dart' as http;


class AuthRepositoryImpl {
  final String _baseUrl = 'http://10.0.2.2:3000'; 

  Future<void> signUpWithEmail(String name, String email, String password) async {
    final url = Uri.parse('$_baseUrl/signup');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 201) {
      final responseData = json.decode(response.body);
      throw Exception(responseData['message'] ?? 'Failed to sign up.');
    }
  }

  // --- loginWithEmail will return user data and a token ---
  Future<Map<String, dynamic>> loginWithEmail(String email, String password) async {
    final url = Uri.parse('$_baseUrl/login');
    
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    ).timeout(const Duration(seconds: 10));

    final responseData = json.decode(response.body);

    if (response.statusCode != 200) {
      throw Exception(responseData['message'] ?? 'Failed to log in.');
    }
    
    // The server now sends back a map with 'token' and 'user' objects
    if (responseData['token'] == null || responseData['user'] == null) {
      throw Exception('Login response is missing data.');
    }
    
    print('Login successful! User data received.');
    return responseData; // Return the whole map
  }

  // Function to get all courses from the server ---
  Future<List<dynamic>> getAllCourses({String? tag}) async {
    String urlString = '$_baseUrl/courses';
    if (tag != null && tag != 'All') {
      urlString += '?tag=${Uri.encodeComponent(tag)}';
    }
    
    final url = Uri.parse(urlString);
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load courses from server.');
      }
    } catch (e) {
      throw Exception('Failed to load courses. Check connection.');
    }
  }
  
  // Function to fetch all unique tags ---
  Future<List<String>> getAllTags() async {
    final url = Uri.parse('$_baseUrl/tags');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data.map((tag) => tag.toString()).toList();
      } else {
        throw Exception('Failed to load tags.');
      }
    } catch (e) {
      throw Exception('Failed to load tags. Check connection.');
    }
  }

  Future<Map<String, dynamic>> getProfile(String token) async {
    final url = Uri.parse('$_baseUrl/profile');
    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', 
      },
    ).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Failed to load profile.');
    }
    return json.decode(response.body);
  }


  Future<List<dynamic>> searchCourses(String query) async {
  // We encode the query to handle spaces and special characters safely
  final url = Uri.parse('$_baseUrl/courses/search?q=${Uri.encodeComponent(query)}');
  try {
    final response = await http.get(url).timeout(const Duration(seconds: 10));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to search courses.');
    }
  } catch (e) {
    throw Exception('Failed to search. Check connection.');
  }
}


Future<Map<String, dynamic>> getCourseDetails(int courseId) async {
    final url = Uri.parse('$_baseUrl/course/$courseId');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load course details from server.');
      }
    } catch (e) {
      throw Exception('Failed to load course details. Check connection.');
    }
  }


Future<void> updateSubscription(String token, String planName) async {
  final url = Uri.parse('$_baseUrl/subscribe');
  try {
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token', // Send the user's token for authentication
      },
      body: json.encode({
        'planName': planName,
      }),
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      final responseData = json.decode(response.body);
      throw Exception(responseData['message'] ?? 'Failed to update subscription.');
    }
  } catch (e) {
    throw Exception('Failed to subscribe. Check your connection.');
  }
}


Future<List<dynamic>> getMyCourses(String token) async {
  final url = Uri.parse('$_baseUrl/my-courses');
  try {
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load your enrolled courses.');
    }
  } catch (e) {
    throw Exception('Failed to load courses. Check connection.');
  }
}


Future<void> enrollInCourse(String token, int courseId) async {
  final url = Uri.parse('$_baseUrl/enroll');
  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: json.encode({'courseId': courseId}),
  );
  if (response.statusCode != 201 && response.statusCode != 200) {
    throw Exception('Failed to save course.');
  }
}

Future<void> unenrollFromCourse(String token, int courseId) async {
  final url = Uri.parse('$_baseUrl/unenroll');
  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: json.encode({'courseId': courseId}),
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to unsave course.');
  }
}


Future<void> completeLesson(String token, int lessonId) async {
  final url = Uri.parse('$_baseUrl/lessons/complete');
  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: json.encode({'lessonId': lessonId}),
  ).timeout(const Duration(seconds: 15));

  if (response.statusCode != 200) {
    throw Exception('Failed to complete lesson.');
  }
}

Future<List<dynamic>> getCompletedCourses(String token) async {
  final url = Uri.parse('$_baseUrl/courses/completed');
  final response = await http.get(
    url,
    headers: {'Authorization': 'Bearer $token'},
  );
  if (response.statusCode == 200) {
    return json.decode(response.body);
  } else {
    throw Exception('Failed to load completed courses.');
  }
}

Future<Map<String, dynamic>> updateProfile(String token, {String? name, String? profilePictureUrl}) async {
  final url = Uri.parse('$_baseUrl/profile');
  
  final Map<String, dynamic> body = {};
  if (name != null) body['name'] = name;
  if (profilePictureUrl != null) body['profile_picture_url'] = profilePictureUrl;

  final response = await http.put(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: json.encode(body),
  );

  final responseData = json.decode(response.body);
  if (response.statusCode == 200) {
    return responseData['user']; // Return the updated user object
  } else {
    throw Exception(responseData['message'] ?? 'Failed to update profile.');
  }
}
}