import 'dart:convert';
import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String? googlePhoto(User user) {
  for (final identity in user.identities ?? <UserIdentity>[]) {
    if (identity.provider != 'google') continue;
    final info = identity.identityData;
    final uri = Uri.tryParse(
      (info?['picture'] ?? info?['avatar_url'] ?? '').toString(),
    );
    if (uri != null &&
        uri.scheme == 'https' &&
        uri.host.endsWith('.googleusercontent.com')) {
      return uri.toString();
    }
  }
  return null;
}

bool validPdf(Uint8List bytes) =>
    bytes.length >= 12 &&
    ascii.decode(bytes.sublist(0, 5), allowInvalid: true) == '%PDF-' &&
    latin1
        .decode(bytes.sublist(bytes.length > 1024 ? bytes.length - 1024 : 0))
        .contains('%%EOF');

Future<Uint8List> avatarPng(Uint8List bytes) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      final width = descriptor.width;
      final height = descriptor.height;
      if (width * height > 50000000)
        throw const FormatException('Choose a smaller photo.');
      final codec = await descriptor.instantiateCodec(
        targetWidth: width >= height && width > 768 ? 768 : null,
        targetHeight: height > width && height > 768 ? 768 : null,
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final data = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
          return data!.buffer.asUint8List();
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

class StudentFiles extends ChangeNotifier {
  StudentFiles(this.client, User user)
    : uid = user.id,
      googleUrl = googlePhoto(user) {
    refresh();
  }
  final SupabaseClient client;
  final String uid;
  final String? googleUrl;
  Uint8List? photo;
  bool hasResume = false;
  bool loading = true;
  bool failed = false;
  bool busy = false;
  String get photoPath => '$uid/avatar.png';
  String get pdfPath => '$uid/resume.pdf';
  StorageFileApi get photos => client.storage.from('student-photos');
  StorageFileApi get resumes => client.storage.from('student-resumes');

  Future<void> refresh() async {
    loading = true;
    failed = false;
    notifyListeners();
    try {
      await Future.wait([
        () async {
          if ((await photos.list(
            path: uid,
          )).any((f) => f.name == 'avatar.png')) {
            photo = await photos.download(photoPath);
          } else {
            photo = null;
          }
        }(),
        () async {
          hasResume = (await resumes.list(
            path: uid,
          )).any((f) => f.name == 'resume.pdf');
        }(),
      ]);
    } catch (_) {
      failed = true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> pickAndUpload({required bool pdf}) async {
    if (busy || loading) return false;
    busy = true;
    notifyListeners();
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          if (pdf)
            const XTypeGroup(
              label: 'PDF',
              extensions: ['pdf'],
              mimeTypes: ['application/pdf'],
              uniformTypeIdentifiers: ['com.adobe.pdf'],
            )
          else
            const XTypeGroup(
              label: 'Photo',
              extensions: ['jpg', 'jpeg', 'png', 'webp'],
              mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
              uniformTypeIdentifiers: [
                'public.jpeg',
                'public.png',
                'org.webmproject.webp',
              ],
            ),
        ],
      );
      if (file == null) return false;
      final limit = pdf ? 10 : 5;
      if (await file.length() > limit * 1024 * 1024)
        throw FormatException('Choose a file up to $limit MB.');
      final bytes = await file.readAsBytes();
      if (client.auth.currentUser?.id != uid)
        throw StateError('Session changed');
      if (pdf) {
        if (!validPdf(bytes))
          throw const FormatException('Choose a valid PDF document.');
        await resumes.uploadBinary(
          pdfPath,
          bytes,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'application/pdf',
            cacheControl: '0',
          ),
        );
        hasResume = true;
      } else {
        final png = await avatarPng(bytes);
        await photos.uploadBinary(
          photoPath,
          png,
          fileOptions: const FileOptions(
            upsert: true,
            contentType: 'image/png',
            cacheControl: '0',
          ),
        );
        photo = png;
      }
      return true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> restoreGoogle() async {
    busy = true;
    notifyListeners();
    try {
      await photos.remove([photoPath]);
      photo = null;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
