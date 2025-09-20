import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../subscription/subscription_page.dart';
import '../course_playing/course_playing_page.dart';

class CourseDetailsPage extends StatefulWidget {
  final int courseId;
  final String token;

  const CourseDetailsPage({
    super.key,
    required this.courseId,
    required this.token,
  });

  @override
  State<CourseDetailsPage> createState() => _CourseDetailsPageState();
}

class _CourseDetailsPageState extends State<CourseDetailsPage> {
  final AuthRepositoryImpl _repo = AuthRepositoryImpl();
  Map<String, dynamic>? _courseDetails;
  bool _isLoading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _fetchCourseDetails();
  }

  Future<void> _fetchCourseDetails() async {
    try {
      final details = await _repo.getCourseDetails(widget.courseId);
      if (mounted) {
        setState(() {
          _courseDetails = details;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error.isNotEmpty
                  ? Center(child: Text(_error))
                  : _buildContent(),
          if (!_isLoading && _error.isEmpty) _buildEnrollButton(),
        ],
      ),
    );
  }

  Widget _buildEnrollButton() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SubscriptionPage(token: widget.token)),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0B3954),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 5,
        ),
        child: const Text(
          'Enroll in Course',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    final course = _courseDetails!;
    final chapters = course['chapters'] as List<dynamic>? ?? [];

    int totalLessons = 0;
    for (var chapter in chapters) {
      totalLessons += (chapter['lessons'] as List<dynamic>? ?? []).length;
    }
    int totalChapters = chapters.length;

    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(course),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(course),
                const SizedBox(height: 24),
                _buildStats(totalChapters, totalLessons),
                const SizedBox(height: 24),
                _buildDescription(course),
                const SizedBox(height: 32),
                if (chapters.isNotEmpty) _buildChapterList(chapters),
              ],
            ),
          ),
        ),
      ],
    );
  }

  SliverAppBar _buildSliverAppBar(Map<String, dynamic> course) {
    return SliverAppBar(
      expandedHeight: 220.0,
      backgroundColor: const Color(0xFFF8F1F1),
      pinned: true,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: const Color.fromRGBO(255, 255, 255, 0.8),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Image.asset(
          course['image_url'] ?? 'assets/course_1.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image, size: 50, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (course['tags'] as String? ?? 'General').replaceAll(',', ' • '),
          style: const TextStyle(
            fontFamily: 'Clash Display',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          course['title'] ?? 'No Title',
          style: const TextStyle(
            fontFamily: 'Clash Display',
            fontWeight: FontWeight.w600,
            fontSize: 28,
            color: Color(0xFF1B1B1B),
          ),
        ),
      ],
    );
  }

  Widget _buildStats(int chapters, int lessons) {
    return Row(
      children: [
        _buildStatChip('$chapters Chapters', const Color(0xFF0B3954)),
        const SizedBox(width: 12),
        _buildStatChip('$lessons Lessons', const Color(0xFFFAAD3B)),
      ],
    );
  }

  Widget _buildStatChip(String text, Color color) {
    return Chip(
      label: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildDescription(Map<String, dynamic> course) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            fontFamily: 'Clash Display',
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Color(0xFF1B1B1B),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          course['description'] ?? 'No description available.',
          style: const TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 14,
            color: Colors.black54,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildChapterList(List<dynamic> chapters) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Course Content',
          style: TextStyle(
            fontFamily: 'Clash Display',
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: Color(0xFF1B1B1B),
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: chapters.length,
          itemBuilder: (context, index) {
            return _buildChapterCard(chapters[index], index);
          },
        ),
      ],
    );
  }

  Widget _buildChapterCard(Map<String, dynamic> chapter, int chapterIndex) {
    final lessons = chapter['lessons'] as List<dynamic>? ?? [];
    final totalDuration = lessons.fold(0, (sum, item) => sum + ((item['duration_minutes'] ?? 0) as int));
    final durationHours = totalDuration ~/ 60;
    final durationMinutes = totalDuration % 60;

    String durationText = '';
    if (durationHours > 0) durationText += '${durationHours}hr ';
    if (durationMinutes > 0 || durationHours == 0) durationText += '${durationMinutes}min';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CoursePlayingPage(
              courseDetails: _courseDetails!,
              initialChapterIndex: chapterIndex,
              // Pass the token to the next page
              token: widget.token,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chapter ${chapter['chapter_number']}: ${chapter['title'] ?? 'No Title'}',
                style: const TextStyle(
                  fontFamily: 'Clash Display',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.play_circle_outline, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${lessons.length} lessons',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Icon(Icons.circle, size: 4, color: Colors.grey),
                  ),
                  const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    durationText.trim(),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}