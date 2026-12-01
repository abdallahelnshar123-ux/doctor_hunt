import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';

import '../service/location_service.dart';

@lazySingleton
class LocationRepository {
  final LocationService _locationService;

  const LocationRepository(this._locationService);

  Future<Either<Failure, Position>> getCurrentPosition() async {
    try {
      final isServiceEnabled = await _locationService.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        return const Left(ServerFailure('gps_disabled'));
      }

      var permission = await _locationService.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _locationService.requestPermission();
        if (permission == LocationPermission.denied) {
          return const Left(ServerFailure('location_permission_denied'));
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const Left(
          ServerFailure('location_permission_permanently_denied'),
        );
      }

      final position = await _locationService.getCurrentPosition();
      return Right(position);
    } on TimeoutException {
      return const Left(NetworkFailure('location_offline_warning'));
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, String?>> getAddressFromCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final address = await _locationService.getAddressFromCoordinates(
        latitude: latitude,
        longitude: longitude,
      );
      return Right(address);
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
