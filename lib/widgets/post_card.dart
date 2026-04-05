import 'package:flutter/material.dart';
import 'package:appwrite/models.dart' hide Row;
import 'package:cached_network_image/cached_network_image.dart';
import '../environment.dart';
import '../services/post_service.dart';

class PostCard extends StatelessWidget {
  final Document post;
  final String currentUserId;
  final VoidCallback onPostUpdated;

  PostCard(
      {super.key,
      required this.post,
      required this.currentUserId,
      required this.onPostUpdated});

  final PostService _postService = PostService();

  @override
  Widget build(BuildContext context) {
    bool isOwner = post.data['userId'] == currentUserId;

    // Ensure this matches your Appwrite Console Project ID and Bucket ID
    final String fileId = post.data['imageID'] ?? '';
    final String imageUrl =
        '${Environment.appwritePublicEndpoint}/storage/buckets/${Environment.storageBucketId}/files/$fileId/view?project=${Environment.appwriteProjectId}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(post.data['userId'] ?? "User",
              style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: isOwner
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async {
                    await _postService.deletePost(post.$id, fileId);
                    onPostUpdated();
                  },
                )
              : null,
        ),
        // Using CachedNetworkImage for better performance
        CachedNetworkImage(
          imageUrl: imageUrl,
          width: double.infinity,
          height: 300,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
              height: 300,
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator())),
          errorWidget: (context, url, error) => Container(
              height: 300,
              color: Colors.grey[100],
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.broken_image, size: 50, color: Colors.grey),
                  Text("Image failed to load")
                ],
              )),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(post.data['caption'] ?? "",
              style: const TextStyle(fontSize: 16)),
        ),
        const Divider(),
      ],
    );
  }
}
