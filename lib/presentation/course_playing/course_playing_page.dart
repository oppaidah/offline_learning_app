import 'package:flutter/material.dart';
import '../../data/repositories/auth_repository_impl.dart';

class CoursePlayingPage extends StatefulWidget {
  final Map<String, dynamic> courseDetails;
  final int initialChapterIndex;
  final String token;

  const CoursePlayingPage({
    super.key,
    required this.courseDetails,
    required this.initialChapterIndex,
    required this.token,
  });

  @override
  State<CoursePlayingPage> createState() => _CoursePlayingPageState();
}

class _CoursePlayingPageState extends State<CoursePlayingPage> {
  final AuthRepositoryImpl _repo = AuthRepositoryImpl();
  Set<int> _completedLessonIds = {};

  late Map<String, dynamic> _currentlyPlayingLesson;
  late List<dynamic> _lessonsInCurrentChapter;
  late Map<String, dynamic> _currentChapter;

  @override
  void initState() {
    super.initState();
    _currentChapter = widget.courseDetails['chapters'][widget.initialChapterIndex];
    _lessonsInCurrentChapter = _currentChapter['lessons'] as List<dynamic>? ?? [];
    if (_lessonsInCurrentChapter.isNotEmpty) {
      _currentlyPlayingLesson = _lessonsInCurrentChapter[0];
    }
    // In a future step, you could pre-load completed lessons from the server here.
  }

  Future<void> _markLessonAsComplete(int lessonId) async {
    // If already complete, do nothing
    if (_completedLessonIds.contains(lessonId)) return;

    // Update the UI instantly for a good user experience
    setState(() {
      _completedLessonIds.add(lessonId);
    });

    try {
      // Call the server to permanently save the completion
      await _repo.completeLesson(widget.token, lessonId);
    } catch (e) {
      // If the server call fails, revert the UI change and show an error
      setState(() {
        _completedLessonIds.remove(lessonId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error marking lesson as complete.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F1F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        children: [
          _buildVideoPlayer(),
          _buildTitleSection(),
          Expanded(child: _buildLessonsList()),
        ],
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(widget.courseDetails['image_url'] ?? 'assets/course_1.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        color: Colors.black.withOpacity(0.4),
        child: const Icon(Icons.play_arrow, color: Colors.white, size: 80),
      ),
    );
  }

  Widget _buildTitleSection() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.courseDetails['title'] ?? 'Course Title',
            style: const TextStyle(
              fontFamily: 'Clash Display',
              fontWeight: FontWeight.w600,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chapter ${_currentChapter['chapter_number']}: ${_currentChapter['title']}',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonsList() {
    if (_lessonsInCurrentChapter.isEmpty) {
      return const Center(child: Text('No lessons available for this chapter.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: _lessonsInCurrentChapter.length,
      itemBuilder: (context, index) {
        final lesson = _lessonsInCurrentChapter[index];
        final isPlaying = lesson['id'] == _currentlyPlayingLesson['id'];
        final isCompleted = _completedLessonIds.contains(lesson['id']);
        return _buildLessonTile(lesson, isPlaying, isCompleted);
      },
    );
  }

  Widget _buildLessonTile(Map<String, dynamic> lesson, bool isPlaying, bool isCompleted) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentlyPlayingLesson = lesson;
        });
        _markLessonAsComplete(lesson['id']);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isPlaying ? const Color(0xFF0B3954) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 5,
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isPlaying ? Colors.white.withOpacity(0.1) : const Color(0xFFF8F1F1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted ? Icons.check : Icons.play_arrow,
                color: isPlaying ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lesson ${lesson['lesson_number']}',
                    style: TextStyle(fontSize: 12, color: isPlaying ? Colors.white70 : Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lesson['title'] ?? 'No Title',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isPlaying ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}