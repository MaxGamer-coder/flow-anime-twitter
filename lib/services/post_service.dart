import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:flutter/foundation.dart';
import '../environment.dart';

class PostService {
  late Client client;
  late Databases databases;
  late Storage storage;

  PostService() {
    client = Client()
      ..setEndpoint(Environment.appwritePublicEndpoint)
      ..setProject(Environment.appwriteProjectId);
    databases = Databases(client);
    storage = Storage(client);
  }

  Future<List<Document>> getPosts() async {
    try {
      final res = await databases.listDocuments(
        databaseId: Environment.databaseId,
        collectionId: Environment.postsCollectionId,
        queries: [Query.orderDesc('\$createdAt')],
      );
      return res.documents;
    } catch (e) {
      return [];
    }
  }

  Future<List<Document>> getUserPosts(String userId) async {
    try {
      final res = await databases.listDocuments(
        databaseId: Environment.databaseId,
        collectionId: Environment.postsCollectionId,
        queries: [
          Query.equal('userId', userId),
          Query.orderDesc('\$createdAt')
        ],
      );
      return res.documents;
    } catch (e) {
      return [];
    }
  }

  Future<void> createPost(
      String userId, String imagePath, String caption) async {
    try {
      final uploadedFile = await storage.createFile(
        bucketId: Environment.storageBucketId,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: imagePath),
      );
      await databases.createDocument(
        databaseId: Environment.databaseId,
        collectionId: Environment.postsCollectionId,
        documentId: ID.unique(),
        data: {
          'userId': userId,
          'imageID': uploadedFile.$id,
          'caption': caption,
        },
      );
    } catch (e) {
      debugPrint("Post Creation Error: $e");
    }
  }

  Future<void> editPost(String docId, String caption) async {
    try {
      await databases.updateDocument(
        databaseId: Environment.databaseId,
        collectionId: Environment.postsCollectionId,
        documentId: docId,
        data: {'caption': caption},
      );
    } catch (e) {
      debugPrint("Edit Error: $e");
    }
  }

  Future<void> deletePost(String docId, String imageId) async {
    try {
      await databases.deleteDocument(
        databaseId: Environment.databaseId,
        collectionId: Environment.postsCollectionId,
        documentId: docId,
      );
      await storage.deleteFile(
        bucketId: Environment.storageBucketId,
        fileId: imageId,
      );
    } catch (e) {
      debugPrint("Delete Error: $e");
    }
  }
}
