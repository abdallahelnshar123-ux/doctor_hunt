import 'package:doctor_hunt/apps/features/common/specialties/data/models/specialty_model.dart';

import '../../../../../../core/constants/firestore_constants.dart';
import '../../../../../../core/data/models/doctor/doctor_availability.dart';
import '../../../../../../core/data/models/doctor/doctor_availability_dto.dart';
import '../../../../../../core/data/models/doctor/rating.dart';
import '../../../../../../core/data/models/doctor/rating_dto.dart';
import '../../../../../../core/mapper/review_dto_mapper.dart';
import '../../../../../../core/mapper/review_mapper.dart';
import '../../../domain/entity/user/user_roles.dart';
import '../../../domain/entity/user/auth_providers.dart';
import 'app_user_dto.dart';

class DoctorDto extends AppUserDto {
  final SpecialtyModel specialty;
  final bool active;
  final bool disabled;
  final double? consultationFee;
  final Rating rating;
  final DoctorAvailability? availability;
  final double? latitude;
  final double? longitude;
  final String? clinicAddress;
  final String? bio;

  const DoctorDto({
    required super.id,
    required super.email,
    required super.name,
    required super.provider,
    super.image,
    super.phone,
    required this.specialty,
    required this.active,
    this.disabled = false,
    this.consultationFee,
    required this.rating,
    this.availability,
    this.latitude,
    this.longitude,
    this.clinicAddress,
    this.bio,
  }) : super(role: UserRoles.doctor);

  factory DoctorDto.fromJson(Map<String, dynamic> json) {
    return DoctorDto(
      id: json[FirestoreConstants.id]?.toString() ?? '',
      name: json[FirestoreConstants.name]?.toString() ?? '',
      email: json[FirestoreConstants.email]?.toString() ?? '',
      provider: UserAuthProvider.values.firstWhere(
        (element) => element.name == json[FirestoreConstants.provider],
        orElse: () => UserAuthProvider.emailPassword,
      ),
      image: json[FirestoreConstants.image]?.toString(),
      phone: json[FirestoreConstants.phone]?.toString(),
      specialty: SpecialtyModel.fromMap(
        Map<String, dynamic>.from(
          json[FirestoreConstants.specialty] as Map? ?? {},
        ),
      ),
      active: json[FirestoreConstants.active] as bool? ?? false,
      disabled: json[FirestoreConstants.disabled] as bool? ?? false,
      consultationFee: (json[FirestoreConstants.consultationFee] as num?)
          ?.toDouble(),
      rating: json[FirestoreConstants.rating] != null
          ? _ratingFromJson(
              Map<String, dynamic>.from(json[FirestoreConstants.rating] as Map),
            )
          : const Rating(rating: 0.0, reviews: []),
      availability: json[FirestoreConstants.availability] != null
          ? _availabilityFromJson(
              Map<String, dynamic>.from(
                json[FirestoreConstants.availability] as Map,
              ),
            )
          : null,
      latitude: (json[FirestoreConstants.latitude] as num?)?.toDouble(),
      longitude: (json[FirestoreConstants.longitude] as num?)?.toDouble(),
      clinicAddress: json[FirestoreConstants.clinicAddress]?.toString(),
      bio: json[FirestoreConstants.bio]?.toString(),
    );
  }

  static Rating _ratingFromJson(Map<String, dynamic> json) {
    final dto = RatingDto.fromFireStore(json);
    return Rating(
      rating: dto.rating,
      reviewsCount: dto.reviewsCount,
      totalRatingSum: dto.totalRatingSum,
      reviews: dto.reviews.map((r) => r.toDomain()).toList(),
    );
  }

  static DoctorAvailability _availabilityFromJson(Map<String, dynamic> json) {
    final dto = DoctorAvailabilityDto.fromFireStore(json);
    return DoctorAvailability(
      workingDays: dto.workingDays,
      startTime: dto.startTime,
      endTime: dto.endTime,
      slotDuration: dto.slotDuration,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      FirestoreConstants.id: id,
      FirestoreConstants.name: name,
      FirestoreConstants.email: email,
      FirestoreConstants.provider: provider.name,
      FirestoreConstants.image: image,
      FirestoreConstants.role: role.name,
      FirestoreConstants.phone: phone,
      FirestoreConstants.specialty: specialty.toJson(),
      FirestoreConstants.active: active,
      FirestoreConstants.disabled: disabled,
      FirestoreConstants.consultationFee: consultationFee,
      FirestoreConstants.rating: _ratingToJson(rating),
      if (availability != null)
        FirestoreConstants.availability: _availabilityToJson(availability!),
      FirestoreConstants.latitude: latitude,
      FirestoreConstants.longitude: longitude,
      FirestoreConstants.clinicAddress: clinicAddress,
      FirestoreConstants.bio: bio,
    };
  }

  DoctorDto copyWith({
    String? id,
    String? email,
    String? name,
    UserAuthProvider? provider,
    String? image,
    String? phone,
    SpecialtyModel? specialty,
    bool? active,
    bool? disabled,
    double? consultationFee,
    Rating? rating,
    DoctorAvailability? availability,
    double? latitude,
    double? longitude,
    String? clinicAddress,
    String? bio,
  }) {
    return DoctorDto(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      image: image ?? this.image,
      phone: phone ?? this.phone,
      specialty: specialty ?? this.specialty,
      active: active ?? this.active,
      disabled: disabled ?? this.disabled,
      consultationFee: consultationFee ?? this.consultationFee,
      rating: rating ?? this.rating,
      availability: availability ?? this.availability,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      clinicAddress: clinicAddress ?? this.clinicAddress,
      bio: bio ?? this.bio,
    );
  }

  Map<String, dynamic> _ratingToJson(Rating rating) {
    return RatingDto(
      rating: rating.rating,
      reviewsCount: rating.reviewsCount,
      totalRatingSum: rating.totalRatingSum,
      reviews: rating.reviews.map((r) => r.toDto()).toList(),
    ).toFireStore();
  }

  Map<String, dynamic> _availabilityToJson(DoctorAvailability availability) {
    return DoctorAvailabilityDto(
      workingDays: availability.workingDays,
      startTime: availability.startTime,
      endTime: availability.endTime,
      slotDuration: availability.slotDuration,
    ).toFireStore();
  }

  @override
  List<Object?> get props => [
    ...super.props,
    specialty,
    active,
    disabled,
    consultationFee,
    rating,
    availability,
    latitude,
    longitude,
    clinicAddress,
    bio,
  ];
}
