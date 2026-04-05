import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:flutter/foundation.dart';
import '../environment.dart';

class AuthService {
  late Client client;
  late Account account;
  late Storage storage;

  AuthService() {
    client = Client()
      ..setEndpoint(Environment.appwritePublicEndpoint)
      ..setProject(Environment.appwriteProjectId);
    account = Account(client);
    storage = Storage(client);
  }

  // FIXED: Restored signUp for auth_screen.dart
  Future<User?> signUp(String email, String password, String name) async {
    try {
      return await account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );
    } catch (e) {
      debugPrint("Sign Up Error: $e");
      return null;
    }
  }

  // FIXED: Restored login for auth_screen.dart
  Future<Session?> login(String email, String password) async {
    try {
      return await account.createEmailPasswordSession(
        email: email,
        password: password,
      );
    } catch (e) {
      debugPrint("Login Error: $e");
      return null;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      return await account.get();
    } catch (e) {
      return null;
    }
  }

  // Logic for your TikTok UI: Updates Name, Bio, and Profile Pic ID
  Future<void> updateUserProfile(
      {String? name, String? bio, String? profilePicId}) async {
    try {
      if (name != null && name.isNotEmpty) {
        await account.updateName(name: name);
      }

      final currentPrefs = await account.getPrefs();
      Map<String, dynamic> newPrefs =
          Map<String, dynamic>.from(currentPrefs.data);

      if (bio != null) newPrefs['bio'] = bio;
      if (profilePicId != null) newPrefs['profilePicId'] = profilePicId;

      await account.updatePrefs(prefs: newPrefs);
    } catch (e) {
      debugPrint("Update Profile Error: $e");
    }
  }

  // Helper for edit_profile_screen.dart to upload the file first
  Future<String?> uploadProfilePicture(String filePath) async {
    try {
      final file = await storage.createFile(
        bucketId: Environment.storageBucketId,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: filePath),
      );
      return file.$id;
    } catch (e) {
      debugPrint("Upload Error: $e");
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await account.deleteSession(sessionId: 'current');
    } catch (e) {
      debugPrint("Logout Error: $e");
    }
  }
}
