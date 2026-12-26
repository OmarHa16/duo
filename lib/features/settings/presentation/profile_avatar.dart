import 'package:duo/core/localization/generated/app_localizations.dart';
import 'package:duo/features/auth/application/session_controller.dart';
import 'package:duo/features/settings/application/profile_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// A round profile picture: the photo when there is one, otherwise the first
/// letter of the name on the primary colour.
class ProfileAvatar extends StatelessWidget {
  /// Creates an avatar for [name] with an optional stored [photoBase64].
  const ProfileAvatar({
    required this.name,
    this.photoBase64,
    this.radius = 18,
    super.key,
  });

  /// The person's display name, used for the initial.
  final String name;

  /// The stored photo, base64 encoded. Null shows the initial.
  final String? photoBase64;

  /// Radius of the circle in logical pixels.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final photo = decodeProfilePhoto(photoBase64);
    if (photo != null) {
      return CircleAvatar(radius: radius, backgroundImage: MemoryImage(photo));
    }
    final trimmed = name.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed.substring(0, 1);
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      child: Text(
        initial.toUpperCase(),
        style: TextStyle(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.9,
        ),
      ),
    );
  }
}

/// The app-bar action on every tab: your picture at the top right. Tapping it
/// opens the Profile tab, where the picture and details can be edited.
class ProfileAvatarAction extends ConsumerWidget {
  /// Creates the action.
  const ProfileAvatarAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(sessionProvider).profile;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: IconButton(
        tooltip: l10n.navProfile,
        onPressed: () => context.go('/settings'),
        icon: ProfileAvatar(
          name: profile?.displayName ?? '',
          photoBase64: profile?.photoBase64,
        ),
      ),
    );
  }
}
