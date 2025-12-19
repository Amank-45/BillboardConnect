import 'package:billboards/ui/views/profile/profile_notifier.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _canSaveChanges = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _nameController.addListener(_checkForChanges);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(editableProfileProvider.notifier).fetchProfile();
    });
  }

  @override
  void dispose() {
    _nameController.removeListener(_checkForChanges);
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _checkForChanges() {
    final profileState = ref.read(editableProfileProvider);
    if (profileState.userProfile == null) return;

    final nameChanged = profileState.userProfile!['name'] != _nameController.text;
    final imageChanged = profileState.localImageFile != null;

    if (_canSaveChanges != (nameChanged || imageChanged)) {
      setState(() {
        _canSaveChanges = nameChanged || imageChanged;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ProfileState>(editableProfileProvider, (previous, next) {
      if (next.message != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.message!),
          backgroundColor: next.status == ProfileStatus.error ? AppColors.error : AppColors.success,
          behavior: SnackBarBehavior.floating,
        ));
      }
      if (next.status == ProfileStatus.success && next.userProfile != null) {
        if (_nameController.text != next.userProfile!['name']) {
          _nameController.text = next.userProfile!['name'];
        }
        if (_emailController.text != next.userProfile!['email']) {
          _emailController.text = next.userProfile!['email'];
        }
        WidgetsBinding.instance.addPostFrameCallback((_) => _checkForChanges());
      }
      if (previous?.localImageFile != next.localImageFile) {
        _checkForChanges();
      }
    });

    final profileState = ref.watch(editableProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.backgoundclr,
      appBar: CustomAppBar(title: 'Profile'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 100.0),
        child: Center(
          child: _buildBody(profileState),
        ),
      ),
    );
  }

  Widget _buildBody(ProfileState state) {
    if (state.status == ProfileStatus.loading || state.status == ProfileStatus.initial) {
      return const CircularProgressIndicator(color: AppColors.primary);
    }
    if (state.status == ProfileStatus.error && state.userProfile == null) {
      return Center(child: Text(state.message ?? 'Could not load profile.', style: const TextStyle(color: AppColors.error)));
    }
    return Stack(
      children: [
        _buildProfileForm(state),
        if (state.status == ProfileStatus.saving)
          Container(
            color: Colors.white.withOpacity(0.5),
            child: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          ),
      ],
    );
  }

  Widget _buildProfileForm(ProfileState state) {
    final user = state.userProfile!;
    ImageProvider<Object>? avatarImage;
    if (state.localImageFile != null) {
      avatarImage = FileImage(state.localImageFile!);
    } else if (user['profile_url'] != null && user['profile_url'].isNotEmpty) {
      avatarImage = NetworkImage(user['profile_url']);
    }

    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey.shade300,
              backgroundImage: avatarImage,
              child: avatarImage == null ? const Icon(Icons.person, size: 80, color: AppColors.surface) : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: () => ref.read(editableProfileProvider.notifier).pickImage(),
                child: const CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.camera_alt, color: AppColors.surface, size: 22),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20.0),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 5))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(label: "Name", controller: _nameController),
              const SizedBox(height: 24),
              _buildTextField(label: "Email Address", controller: _emailController, readOnly: true),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 55,
                child:Buttons(
                  screenWidth: MediaQuery.of(context).size.width * 0.7,
                  text: state.status == ProfileStatus.saving ? 'Saving...' : 'Save Changes',
                  onPressed: state.status == ProfileStatus.saving ? null : _canSaveChanges
                      ? () {
                    FocusScope.of(context).unfocus();
                    ref.read(editableProfileProvider.notifier).saveProfile(newName: _nameController.text);
                  }
                      : null,
                  icon: state.status == ProfileStatus.saving
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.surface,
                      strokeWidth: 2.5,
                    ),
                  )
                      : const Icon(Icons.arrow_forward, color: AppColors.surface),

                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          style: const TextStyle(fontSize: 18),
          decoration: InputDecoration(
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
            fillColor: readOnly ? Colors.grey.shade100 : Colors.transparent,
            filled: readOnly,
          ),
        ),
      ],
    );
  }
}