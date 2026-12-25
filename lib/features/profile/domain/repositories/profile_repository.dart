import 'package:localfixers/features/profile/domain/entities/user_profile.dart';

abstract class ProfileRepository {
  UserProfile getCurrentProfile({required bool isSeller});
}
