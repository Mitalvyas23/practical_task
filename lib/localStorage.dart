// services/local_storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task/post.dart';

class LocalStorageService {
  static const String _postsKey = 'cached_posts';

  Future<void> savePosts(List<Post> posts) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> postJsonList = posts.map((post) => json.encode(post.toJson())).toList();
    await prefs.setStringList(_postsKey, postJsonList);
  }

  Future<List<Post>> getPosts() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? postJsonList = prefs.getStringList(_postsKey);
    if (postJsonList != null) {
      return postJsonList.map((item) => Post.fromJson(json.decode(item))).toList();
    }
    return [];
  }

  Future<void> updatePost(Post updatedPost) async {
    List<Post> currentPosts = await getPosts();
    int index = currentPosts.indexWhere((p) => p.id == updatedPost.id);
    if (index != -1) {
      currentPosts[index] = updatedPost;
      await savePosts(currentPosts);
    }
  }
}