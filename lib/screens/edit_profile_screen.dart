import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  String? _newProfilePicId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final user = await _authService.getCurrentUser();
    if (user != null) {
      _nameController.text = user.name;
      _bioController.text = user.prefs.data['bio'] ?? "";
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final id = await _authService.uploadProfilePicture(image.path);
      setState(() => _newProfilePicId = id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: const CircleAvatar(
                  radius: 40, child: Icon(Icons.add_a_photo)),
            ),
            TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name")),
            TextField(
                controller: _bioController,
                decoration: const InputDecoration(labelText: "Bio")),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () async {
                await _authService.updateUserProfile(
                  name: _nameController.text,
                  bio: _bioController.text,
                  profilePicId: _newProfilePicId,
                );
                if (mounted) Navigator.pop(context);
              },
              child: const Text("Save Changes"),
            )
          ],
        ),
      ),
    );
  }
}
