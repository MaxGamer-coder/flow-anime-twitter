import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' hide Row;
import '../services/post_service.dart';
import '../services/auth_service.dart';
import '../widgets/post_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PostService _postService = PostService();
  final AuthService _authService = AuthService();
  List<Document> _posts = [];
  dynamic _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _currentUser = await _authService.getCurrentUser();
    final posts = await _postService.getPosts();
    if (mounted) {
      setState(() {
        _posts = posts;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Flow",
            style: TextStyle(
                color: Colors.black,
                fontSize: 26,
                fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
              onPressed: () {},
              icon: const Icon(Icons.favorite_border, color: Colors.black)),
          IconButton(
              onPressed: () {},
              icon: const Icon(Icons.send_outlined, color: Colors.black)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView.builder(
                itemCount: _posts.length,
                itemBuilder: (context, index) => PostCard(
                  post: _posts[index],
                  currentUserId: _currentUser?.$id ?? "",
                  onPostUpdated: _loadData, // Refreshes feed after edit/delete
                ),
              ),
            ),
    );
  }
}
