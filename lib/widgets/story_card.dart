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

    // Updated URL construction to fix the "image not appearing" issue
    String imageUrl =
        '${Environment.appwritePublicEndpoint}/storage/buckets/${Environment.storageBucketId}/files/${post.data['imageID']}/view?project=${Environment.appwriteProjectId}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person)),
          title: Text(post.data['userId'],
              style: const TextStyle(fontWeight: FontWeight.bold)),
          trailing: isOwner
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async {
                    await _postService.deletePost(
                        post.$id, post.data['imageID']);
                    onPostUpdated();
                  },
                )
              : null,
        ),
        CachedNetworkImage(
          imageUrl: imageUrl,
          width: double.infinity,
          fit: BoxFit.cover,
          placeholder: (context, url) =>
              Container(height: 200, color: Colors.grey[200]),
          errorWidget: (context, url, error) => const Icon(Icons.broken_image),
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
