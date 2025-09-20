import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../search/search_page.dart';
import '../course_details/course_details_page.dart';
import '../profile/profile_page.dart';
import '../widgets/custom_fab_menu.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final String token;

  const HomePage({
    super.key,
    required this.userData,
    required this.token,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthRepositoryImpl _repo = AuthRepositoryImpl();

  List<dynamic> _courses = [];
  bool _isLoading = true;
  String _error = '';

  List<String> _allTags = [];
  String _selectedTag = 'All';
  bool _showFilters = true;

  // --- A set to hold the IDs of saved courses for quick access ---
  Set<int> _savedCourseIds = {};

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  // --- Now fetches saved courses at the same time ---
  Future<void> _fetchInitialData() async {
  setState(() { _isLoading = true; });
  try {
    final tagsFuture = _repo.getAllTags();
    final coursesFuture = _repo.getAllCourses();
    final myCoursesFuture = _repo.getMyCourses(widget.token);
    
    final results = await Future.wait([tagsFuture, coursesFuture, myCoursesFuture]);

    if (mounted) {
      setState(() {
        _allTags = ['All', ...results[0]];
        _courses = results[1];
        _savedCourseIds = results[2].map<int>((course) => course['id']).toSet();
      });
    }
  } catch (e) {
    if (mounted) setState(() { _error = e.toString().replaceAll('Exception: ', ''); });
  } finally {
    if (mounted) setState(() { _isLoading = false; });
  }
}
  
  Future<void> _filterCourses(String tag) async {
    final newTag = _selectedTag == tag ? 'All' : tag;
    setState(() { _isLoading = true; _selectedTag = newTag; });
    try {
      final courses = await _repo.getAllCourses(tag: newTag);
      if (mounted) setState(() { _courses = courses; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString().replaceAll('Exception: ', ''); });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  // --- Robust function to handle saving/unsaving courses ---
  Future<void> _toggleSaveCourse(int courseId, bool isCurrentlySaved) async {
    // Update the UI immediately for a responsive feel
    setState(() {
      if (isCurrentlySaved) {
        _savedCourseIds.remove(courseId);
      } else {
        _savedCourseIds.add(courseId);
      }
    });

    try {
      // Then, make the actual request to the server
      if (isCurrentlySaved) {
        await _repo.unenrollFromCourse(widget.token, courseId);
      } else {
        await _repo.enrollInCourse(widget.token, courseId);
      }
    } catch (e) {
      // If the server call fails, revert the UI change and show an error
      setState(() {
        if (isCurrentlySaved) {
          _savedCourseIds.add(courseId); // Add it back
        } else {
          _savedCourseIds.remove(courseId); // Remove it again
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Could not update saved courses.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildAppBar(),
                    const SizedBox(height: 30),
                    _buildTitle(),
                    const SizedBox(height: 30),
                    _buildSearchBar(),
                    const SizedBox(height: 20),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: Visibility(
                        visible: _showFilters,
                        child: _buildCategoryList(),
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildCourseSection(
                      title: _selectedTag == 'All' ? "Available Courses" : _selectedTag,
                      courses: _courses,
                    ),
                  ],
                ),
              ),
            ),
            CustomFabMenu(
              currentPage: 'home',
              userData: widget.userData,
              token: widget.token,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAppBar() {
    final userName = widget.userData['name'] ?? 'User';
    final profilePicUrl = widget.userData['profile_picture_url'] ?? 'assets/profile_pic.png';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Hello, $userName',
            style: const TextStyle(
              fontFamily: 'Montserrat',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Color(0xFF1C1C1C),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                  color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.notifications_outlined, color: Colors.black),
            ),
            const SizedBox(width: 15),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfilePage(
                      userData: widget.userData,
                      token: widget.token,
                    ),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage(profilePicUrl),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SearchPage(
                    token: widget.token,
                    userData: widget.userData,
                  ),
                ),
              );
            },
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                children: [
                  SizedBox(width: 16),
                  Icon(Icons.search, color: Color(0xFF747688)),
                  SizedBox(width: 12),
                  Text(
                    'Search Course',
                    style: TextStyle(color: Color(0xFF747688), fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFAAD3B)),
            ),
            child: Icon(
              Icons.filter_list,
              color: _showFilters ? const Color(0xFF087E8B) : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryList() {
    return SizedBox(
      height: 37,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _allTags.length,
        itemBuilder: (context, index) {
          final tag = _allTags[index];
          final isSelected = _selectedTag == tag;
          return Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ChoiceChip(
              label: Text(tag),
              selected: isSelected,
              onSelected: (selected) => _filterCourses(tag),
              selectedColor: const Color(0xFF0B3954),
              labelStyle: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.black,
              ),
              backgroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildCourseSection({required String title, required List<dynamic> courses}) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: const TextStyle(
                    fontFamily: 'Clash Display',
                    fontWeight: FontWeight.w600,
                    fontSize: 24)),
            if (courses.length > 2)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SearchPage(token: widget.token, userData: widget.userData),
                    ),
                  );
                },
                child: const Text('See All',
                    style: TextStyle(
                        fontFamily: 'Clash Display',
                        fontSize: 14,
                        color: Color(0xFF087E8B))),
              ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 251,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error.isNotEmpty
                  ? Center(child: Text(_error))
                  : courses.isEmpty
                    ? const Center(child: Text("No courses found for this category."))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: courses.length,
                        itemBuilder: (context, index) {
                          final course = courses[index];
                          return _buildCourseCard(
                            courseId: course['id'],
                            imagePath: course['image_url'] ?? 'assets/course_1.png',
                            title: course['title'] ?? 'No Title',
                            author: course['author'] ?? 'Unknown',
                            price: course['price'] ?? 'Free',
                          );
                        },
                      ),
        ),
      ],
    );
  }
  
  Widget _buildCourseCard({
    required int courseId,
    required String imagePath,
    required String title,
    required String author,
    required String price,
  }) {
    final bool isSaved = _savedCourseIds.contains(courseId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailsPage(
              courseId: courseId,
              token: widget.token,
            ),
          ),
        );
      },
      child: Container(
        width: 202,
        margin: const EdgeInsets.only(right: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 201,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    image: DecorationImage(
                        image: AssetImage(imagePath), fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30)),
                    child: Text(price,
                        style: const TextStyle(
                            fontFamily: 'Montserrat',
                            fontWeight: FontWeight.bold,
                            fontSize: 12)),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: GestureDetector(
                    onTap: () => _toggleSaveCourse(courseId, isSaved),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: const Color(0xFF087E8B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(title,
                style: const TextStyle(
                    fontFamily: 'Clash Display',
                    fontWeight: FontWeight.w600,
                    fontSize: 18)),
            Text(author,
                style: const TextStyle(
                    fontFamily: 'Clash Display',
                    fontSize: 12,
                    color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: const TextSpan(
        style: TextStyle(
            fontFamily: 'Clash Display',
            fontSize: 42,
            color: Color(0xFF1B1B1B),
            height: 1.2),
        children: [
          TextSpan(text: "Let's Learn\n"),
          TextSpan(
              text: 'Something New',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}