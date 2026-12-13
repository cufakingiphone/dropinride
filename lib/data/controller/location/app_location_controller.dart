import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:dropinuser/core/helper/string_format_helper.dart';
import 'package:dropinuser/core/utils/my_strings.dart';
import 'package:dropinuser/core/utils/util.dart';
import 'package:dropinuser/data/repo/location/location_search_repo.dart';
import 'package:dropinuser/environment.dart';
import 'package:dropinuser/presentation/components/snack_bar/show_custom_snackbar.dart';

class AppLocationController extends GetxController {
  LocationSearchRepo locationSearchRepo = LocationSearchRepo(apiClient: Get.find());
  Position currentPosition = MyUtils.getDefaultPosition();
  String currentAddress = "${MyStrings.loading.tr}...";
  Position? position;

  static String buildReadableAddress(Placemark placemark) {
    final street = placemark.street ?? '';
    final subLocality = placemark.subLocality ?? '';
    final locality = placemark.locality ?? '';
    final country = placemark.country ?? '';

    return [street, subLocality, locality, country].where((part) => part.isNotEmpty).join(', ');
  }

  Future<Position?> getCurrentPosition() async {
    try {
      final geolocator = GeolocatorPlatform.instance;

      final position = await geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.best,
        ),
      );

      this.position = position;

      String resolvedAddress = '';

      if (Environment.addressPickerFromGoogleMapApi) {
        resolvedAddress = await locationSearchRepo.getActualAddress(position.latitude, position.longitude) ?? '';
      }

      if (resolvedAddress.trim().isEmpty) {
        try {
          final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
          if (placemarks.isNotEmpty) {
            resolvedAddress = buildReadableAddress(placemarks.first);
          }
        } catch (_) {}
      }

      if (resolvedAddress.trim().isEmpty) {
        resolvedAddress = MyStrings.myLocation.tr;
      }

      currentAddress = resolvedAddress;
      currentPosition = position;
      update();

      printX('appLocations position: $currentAddress');
      return position;
    } catch (e) {
      CustomSnackBar.error(errorList: [MyStrings.locationPermissionNeedMSG.tr]);
    }

    return null;
  }

  /// Format address from placemark components
  // `_formatAddress` removed; use `buildReadableAddress` directly.
}
