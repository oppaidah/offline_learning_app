import 'dart:async';
import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../course_details/course_details_page.dart';
import '../widgets/custom_fab_menu.dart';

class SearchPage extends StatefulWidget {
  final String token;
  // --- Accept userData ---
  final Map<String, dynamic> userData;

  const SearchPage({
    super.key, 
    required this.token, 
    required this.userData,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final AuthRepositoryImpl _repo = AuthRepositoryImpl();
  final _searchController = TextEditingController();
  
  List<dynamic> _searchResults = [];
  bool _isLoading = true;
  String _message = "";
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _fetchAllCourses();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _fetchAllCourses() async {
    setState(() { _isLoading = true; _message = ""; });
    try {
      final results = await _repo.getAllCourses();
      if(mounted) {
        setState(() {
          _searchResults = results;
          if (_searchResults.isEmpty) {
            _message = "No courses are available at the moment.";
          }
        });
      }
    } catch (e) {
      if(mounted) setState(() { _message = "Error fetching courses."; });
    } finally {
      if(mounted) setState(() { _isLoading = false; });
    }
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _performSearch(_searchController.text);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) {
      _fetchAllCourses();
      return;
    }
    setState(() { _isLoading = true; _message = ""; });
    try {
      final results = await _repo.searchCourses(query);
      if(mounted) {
        setState(() {
          _searchResults = results;
          if (_searchResults.isEmpty) {
            _message = "No results found for '$query'.";
          }
        });
      }
    } catch (e) {
      if(mounted) setState(() { _message = "Error fetching results."; });
    } finally {
      if(mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search Course',
            prefixIcon: const Icon(Icons.search, color: Color(0xFF747688)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
      // --- The body is now a Stack to layer the FAB ---
      body: Stack(
        children: [
          _buildBody(),
          CustomFabMenu(
            currentPage: 'search', 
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

    if (_searchResults.isEmpty) {
      return Center(
        child: Text(
          _message,
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }
    
    return ListView.builder(
      // --- Added bottom padding for the FAB ---
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final course = _searchResults[index];
        return _buildSearchResultCard(course);
      },
    );
  }

  Widget _buildSearchResultCard(Map<String, dynamic> course) {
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
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course['title'] ?? 'No Title',
                      style: const TextStyle(
                        fontFamily: 'Clash Display',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course['author'] ?? 'Unknown Author',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course['price'] ?? 'Free',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF087E8B),
                      ),
                    ),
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