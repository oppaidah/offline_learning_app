import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../widgets/custom_fab_menu.dart';
import '../course_details/course_details_page.dart';

class MyCoursesPage extends StatefulWidget {
  final String token;
  final Map<String, dynamic> userData;

  const MyCoursesPage({
    super.key,
    required this.token,
    required this.userData,
  });

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

class _MyCoursesPageState extends State<MyCoursesPage> {
  final AuthRepositoryImpl _repo = AuthRepositoryImpl();
  List<dynamic> _myCourses = [];
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchMyCourses();
  }

  Future<void> _fetchMyCourses() async {
    try {
      final courses = await _repo.getMyCourses(widget.token);
      if (mounted) setState(() => _myCourses = courses);
    } catch (e) {
      if (mounted) setState(() => _error = 'Failed to load courses.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      appBar: AppBar(
        title: const Text('My Courses', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          _buildBody(),
          CustomFabMenu(
            currentPage: 'my_courses',
            userData: widget.userData,
            token: widget.token,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error.isNotEmpty) {
      return Center(child: Text(_error));
    }
    if (_myCourses.isEmpty) {
      return const Center(child: Text('You have not saved any courses yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
      itemCount: _myCourses.length,
      itemBuilder: (context, index) {
        return _buildCourseListItem(_myCourses[index]);
      },
    );
  }

  Widget _buildCourseListItem(Map<String, dynamic> course) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailsPage(
              courseId: course['id'],
              token: widget.token,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  course['image_url'] ?? 'assets/course_1.png',
                  width: 80, height: 80, fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course['title'] ?? 'No Title',
                      style: const TextStyle(fontFamily: 'Clash Display', fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(course['author'] ?? 'Unknown Author', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}