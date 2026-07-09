import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The social channels BizEcho publishes to.
enum SocialPlatform { instagram, facebook, google }

extension SocialPlatformX on SocialPlatform {
  String get label {
    switch (this) {
      case SocialPlatform.instagram:
        return 'Instagram';
      case SocialPlatform.facebook:
        return 'Facebook';
      case SocialPlatform.google:
        return 'Google';
    }
  }

  IconData get icon {
    switch (this) {
      case SocialPlatform.instagram:
        return Icons.camera_alt_rounded;
      case SocialPlatform.facebook:
        return Icons.facebook_rounded;
      case SocialPlatform.google:
        return Icons.storefront_rounded;
    }
  }

  Color get color {
    switch (this) {
      case SocialPlatform.instagram:
        return AppColors.instagram;
      case SocialPlatform.facebook:
        return AppColors.facebook;
      case SocialPlatform.google:
        return AppColors.google;
    }
  }
}
