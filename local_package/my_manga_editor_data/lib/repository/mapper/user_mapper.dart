import 'package:my_manga_editor_data/model/app_user.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_user.dart';

extension CloudUserConversion on CloudUser {
  AppUser toAppUser() => AppUser(
        id: uid,
        isAnonymous: isAnonymous,
        displayName: displayName,
        email: email,
        photoUrl: photoUrl,
      );
}
