// screens/post_list_screen.dart
import 'package:flutter/material.dart';
import 'package:task/post.dart';
import 'package:task/postDetailScreen.dart';
import 'package:task/postlistItem.dart';

import 'API_services.dart';
import 'localStorage.dart';

class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});

  @override
  _PostListScreenState createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  List<Post> _posts = [];
  bool _isLoading = true;
  String? _errorMessage;

  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorageService = LocalStorageService();

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // 1. Load from local storage immediately
      final cachedPosts = await _localStorageService.getPosts();
      if (cachedPosts.isNotEmpty) {
        setState(() {
          _posts = cachedPosts;
        });
      }

      // 2. Fetch from API in background (or foreground if no cache)
      final apiPosts = await _apiService.fetchPosts();

      // Merge/update based on API response and local 'isRead' status
      List<Post> mergedPosts = apiPosts.map((apiPost) {
        final cachedPost = cachedPosts.firstWhere(
              (cp) => cp.id == apiPost.id,
          orElse: () => apiPost.copyWith(isRead: false), // Handle copyWith in your Post model
        );
        return apiPost.copyWith(isRead: cachedPost.isRead); // Keep 'isRead' from cache
      }).toList();


      setState(() {
        _posts = mergedPosts;
      });
      await _localStorageService.savePosts(mergedPosts); // Save updated list
    } catch (e) {
      if (_posts.isEmpty) { // Only show error if no cached data to display
        setState(() {
          _errorMessage = e.toString();
        });
      }
      print('Error loading posts: $e'); // Log the actual error
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _markPostAsRead(int postId) async {
    setState(() {
      final postIndex = _posts.indexWhere((post) => post.id == postId);
      if (postIndex != -1) {
        _posts[postIndex].isRead = true;
      }
    });
    await _localStorageService.updatePost(_posts.firstWhere((post) => post.id == postId));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Posts'),
      ),
      body: _isLoading && _posts.isEmpty // Show loading indicator only if no posts are displayed
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null && _posts.isEmpty
          ? Center(child: Text('Error: $_errorMessage\nTap to retry', textAlign: TextAlign.center))
          : RefreshIndicator( // Allow pull-to-refresh
        onRefresh: _loadPosts,
        child: ListView.builder(
          itemCount: _posts.length,
          itemBuilder: (context, index) {
            final post = _posts[index];
            return PostListItem(
              post: post,
              onTap: () async {
                _markPostAsRead(post.id);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PostDetailScreen(postId: post.id),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}