import 'package:dropinuser/data/controller/location/app_location_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocoding/geocoding.dart';

void main() {
  test('buildReadableAddress should combine the available placemark parts', () {
    final placemark = Placemark(
      street: 'Main Street',
      subLocality: 'Downtown',
      locality: 'Accra',
      country: 'Ghana',
    );

    expect(
      AppLocationController.buildReadableAddress(placemark),
      'Main Street, Downtown, Accra, Ghana',
    );
  });
}
