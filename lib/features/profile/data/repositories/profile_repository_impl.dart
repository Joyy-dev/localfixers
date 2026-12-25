import 'package:localfixers/features/profile/domain/entities/user_profile.dart';
import 'package:localfixers/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  @override
  UserProfile getCurrentProfile({required bool isSeller}) {
    if (isSeller) {
      return const UserProfile(
        name: 'Julian Vance',
        email: 'julian@fixora.com',
        roleLabel: 'Pro Service Provider',
      );
    }
    return const UserProfile(
      name: 'Elena Sterling',
      email: 'elena@fixora.com',
      roleLabel: 'Concierge Member',
    );
  }
}
