import 'app_user.dart';
import 'auth_providers.dart';
import 'user_roles.dart';

class AdminEntity extends AppUserEntity {
  const AdminEntity({
    required super.id,
    required super.email,
    required super.name,
    required super.provider,
    super.image,
    super.phone,
  }) : super(role: UserRoles.admin);

  AdminEntity copyWith({
    String? id,
    String? email,
    String? name,
    UserAuthProvider? provider,
    String? image,
    String? phone,
  }) {
    return AdminEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      image: image ?? this.image,
      phone: phone ?? this.phone,
    );
  }

  @override
  AdminEntity copyWithImage(String? newImage) => copyWith(image: newImage);
}
