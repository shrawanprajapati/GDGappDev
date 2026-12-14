import 'package:flutter/material.dart';
import 'club_theme_config.dart';
import 'gdg/gdg_club_page.dart';

/// Live pages and admin previews use the same renderer and saved theme.
class ClubPageFactory {
  ClubPageFactory._();
  static Widget buildPage({
    required ClubPageData data,
    bool preview = false,
    VoidCallback? onRefresh,
    VoidCallback? onEdit,
    VoidCallback? onAddEvent,
    VoidCallback? onAddMember,
  }) => GdgClubPage(
    data: data,
    preview: preview,
    onRefresh: onRefresh,
    onEdit: onEdit,
    onAddEvent: onAddEvent,
    onAddMember: onAddMember,
  );
}
