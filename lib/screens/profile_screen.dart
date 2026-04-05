import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' hide Row;
import '../services/auth_service.dart';
import '../services/post_service.dart';
import '../environment.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final PostService _postService = PostService();
  User? user;
  List<Document> userPosts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final currentUser = await _authService.getCurrentUser();
    if (currentUser != null) {
      final posts = await _postService.getUserPosts(currentUser.$id);
      setState(() {
        user = currentUser;
        userPosts = posts;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    String? picId = user?.prefs.data['profilePicId'];
    String? profilePicUrl = picId != null
        ? '${Environment.appwritePublicEndpoint}/storage/buckets/${Environment.storageBucketId}/files/$picId/view?project=${Environment.appwriteProjectId}'
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.name ?? "Profile",
            style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: DefaultTabController(
        length: 3,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 45,
                    backgroundImage: profilePicUrl != null
                        ? NetworkImage(profilePicUrl)
                        : null,
                    child: profilePicUrl == null
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text("@${user?.name.replaceAll(' ', '').toLowerCase()}",
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 20),
                  // REAL STATS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildStat("0", "Following"),
                      _buildStat("0", "Followers"),
                      _buildStat("${userPosts.length}",
                          "Posts"), // Now shows actual post count
                    ],
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const EditProfileScreen()));
                      _loadProfile();
                    },
                    child: const Text("Edit profile",
                        style: TextStyle(color: Colors.black)),
                  ),
                  const SizedBox(height: 15),
                  Text(user?.prefs.data['bio'] ?? "No bio yet.",
                      textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            const SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  indicatorColor: Colors.black,
                  tabs: [
                    Tab(icon: Icon(Icons.grid_on)),
                    Tab(icon: Icon(Icons.favorite_border)),
                    Tab(icon: Icon(Icons.lock_outline))
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              _buildGrid(),
              const Center(child: Text("No likes yet")),
              const Center(child: Text("Private posts")),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String count, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          Text(count,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    if (userPosts.isEmpty) return const Center(child: Text("No posts yet"));
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, crossAxisSpacing: 1, mainAxisSpacing: 1),
      itemCount: userPosts.length,
      itemBuilder: (context, index) {
        final post = userPosts[index];
        final url =
            '${Environment.appwritePublicEndpoint}/storage/buckets/${Environment.storageBucketId}/files/${post.data['imageID']}/view?project=${Environment.appwriteProjectId}';
        return Image.network(url, fit: BoxFit.cover);
      },
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  const _TabBarDelegate(this.tabBar);
  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;
  @override
  Widget build(context, offset, overlaps) =>
      Container(color: Colors.white, child: tabBar);
  @override
  bool shouldRebuild(_TabBarDelegate old) => false;
}
