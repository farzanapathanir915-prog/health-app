import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../providers/data_provider.dart';
import '../../data/models/wp_post.dart';
import '../../data/models/wp_comment.dart';

class LiveVideoPage extends StatefulWidget {
  const LiveVideoPage({super.key});

  @override
  State<LiveVideoPage> createState() => _LiveVideoPageState();
}

class _LiveVideoPageState extends State<LiveVideoPage> {
  WpPost? _post;
  List<WpComment> _comments = [];
  bool _isLoading = true;
  bool _isPosting = false;
  String _error = '';
  YoutubePlayerController? _controller;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchPost();
  }

  Future<void> _fetchPost() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      // Fetch categories to find 'video' category
      final categories = await dataProvider.fetchWpCategories();
      final videoCategory = categories.firstWhere(
        (cat) => cat.slug == 'video',
        orElse: () => throw Exception('Video category not found'),
      );
      // Fetch posts from 'video' category
      final posts = await dataProvider.fetchPosts(
        categoryId: videoCategory.id,
        perPage: 1,
      );
      if (posts.isNotEmpty) {
        setState(() {
          _post = posts[0];
          _isLoading = false;
        });
        _initializeVideo();
        _fetchComments();
      } else {
        setState(() {
          _error = 'No posts found';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _initializeVideo() {
    if (_post != null) {
      // Extract YouTube video ID from content (placeholder logic)
      final videoId = _extractVideoId(_post!.content);
      if (videoId != null) {
        _controller = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(autoPlay: false, mute: false),
        );
      }
    }
  }

  Future<void> _fetchComments() async {
    if (_post == null) return;
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final comments = await dataProvider.fetchComments(_post!.id);
      setState(() {
        _comments = comments;
      });
    } catch (e) {
      // Handle error, maybe show a snackbar
    }
  }

  Future<void> _postComment() async {
    if (_post == null || _isPosting) return;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final content = _commentController.text.trim();
    if (name.isEmpty || email.isEmpty || content.isEmpty) return;

    setState(() {
      _isPosting = true;
    });

    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      await dataProvider.postComment(
        postId: _post!.id,
        authorName: name,
        authorEmail: email,
        content: content,
      );
      _nameController.clear();
      _emailController.clear();
      _commentController.clear();
      _fetchComments(); // Refresh comments
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Comment posted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to post comment: $e')));
    } finally {
      setState(() {
        _isPosting = false;
      });
    }
  }

  String? _extractVideoId(String content) {
    // Simple regex to find YouTube video ID
    final regExp = RegExp(
      r'(?:youtube\.com\/(?:[^\/]+\/.+\/|(?:v|e(?:mbed)?)\/|.*[?&]v=)|youtu\.be\/)([^"&?\/\s]{11})',
    );
    final match = regExp.firstMatch(content);
    return match?.group(1);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Video')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error.isNotEmpty
          ? Center(child: Text('Error: $_error'))
          : _post == null
          ? const Center(child: Text('No article available'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _post!.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_post!.featuredImageUrl.isNotEmpty)
                    Image.network(_post!.featuredImageUrl),
                  const SizedBox(height: 16),
                  if (_controller != null)
                    YoutubePlayer(
                      controller: _controller!,
                      showVideoProgressIndicator: true,
                    ),
                  const SizedBox(height: 32),
                  const Text(
                    'Comments',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ..._comments.map(
                    (comment) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              comment.authorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(comment.content),
                            Text(
                              comment.date,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Ask Question or Comment:'),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(labelText: 'Comment'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _isPosting ? null : _postComment,
                    child: _isPosting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Publish'),
                  ),
                ],
              ),
            ),
    );
  }
}
