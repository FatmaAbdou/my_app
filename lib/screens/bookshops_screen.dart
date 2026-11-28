import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../bookshop.dart';

class BookshopsScreen extends StatefulWidget {
  const BookshopsScreen({super.key});

  @override
  State<BookshopsScreen> createState() => _BookshopsScreenState();
}

class _BookshopsScreenState extends State<BookshopsScreen> {
  Position? _currentPosition;

  LocationAccuracyStatus? _accuracyStatus;

  bool _isLoading = false;

  String? _errorMessage;

  bool _locationServiceDisabled = false;
  bool _permissionPermanentlyDenied = false;

  @override
  void initState() {
    super.initState();

    _locate();
  }

  // Determine the user's current location.
  Future<Position> _determinePosition() async {
    // 1. Check whether location services are enabled.
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      _locationServiceDisabled = true;

      throw Exception(
        'Location services are disabled. Please enable your phone location.',
      );
    }

    // 2. Check the current permission.
    LocationPermission permission =
        await Geolocator.checkPermission();

    // 3. Request permission if it is denied.
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception(
          'Location permission was denied. Please allow location access.',
        );
      }
    }

    // 4. Handle permanently denied permission.
    if (permission == LocationPermission.deniedForever) {
      _permissionPermanentlyDenied = true;

      throw Exception(
        'Location permission is permanently denied. '
        'Please enable it from your app settings.',
      );
    }

    // Get the current position with a 15-second timeout.
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  // Load the user's position and location accuracy.
  Future<void> _locate() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _locationServiceDisabled = false;
      _permissionPermanentlyDenied = false;
    });

    try {
      final position = await _determinePosition();

      final accuracy = await Geolocator.getLocationAccuracy();

      if (!mounted) return;

      setState(() {
        _currentPosition = position;
        _accuracyStatus = accuracy;
        _isLoading = false;
      });
    } on TimeoutException {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Getting your location took too long. Please try again.';
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  // Calculate the distance between the user and a bookshop.
  double _calculateDistance(Bookshop shop) {
    return Geolocator.distanceBetween(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      shop.latitude,
      shop.longitude,
    );
  }

  // Check in when the user is close enough to a bookshop.
  void _checkIn(Bookshop shop) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'You checked in at ${shop.name}!',
        ),
      ),
    );
  }

  // Format distance in metres or kilometres.
  String _formatDistance(double distance) {
    if (distance < 1000) {
      return '${distance.toStringAsFixed(0)} m away';
    }

    return '${(distance / 1000).toStringAsFixed(2)} km away';
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPreciseLocation =
        _accuracyStatus == LocationAccuracyStatus.precise;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookshops Near You'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh location',
            onPressed: _isLoading ? null : _locate,
          ),
        ],
      ),

      body: SafeArea(
        child: _buildBody(hasPreciseLocation),
      ),
    );
  }

  Widget _buildBody(bool hasPreciseLocation) {
    // Loading state.
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Finding your location...'),
          ],
        ),
      );
    }

    // Error state.
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_off,
                size: 48,
              ),

              const SizedBox(height: 16),

              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 20),

              if (_locationServiceDisabled)
                ElevatedButton.icon(
                  onPressed: () {
                    Geolocator.openLocationSettings();
                  },
                  icon: const Icon(Icons.settings),
                  label: const Text('Open Location Settings'),
                ),

              if (_permissionPermanentlyDenied)
                ElevatedButton.icon(
                  onPressed: () {
                    Geolocator.openAppSettings();
                  },
                  icon: const Icon(Icons.settings),
                  label: const Text('Open App Settings'),
                ),

              if (!_locationServiceDisabled &&
                  !_permissionPermanentlyDenied)
                ElevatedButton(
                  onPressed: _locate,
                  child: const Text('Try Again'),
                ),
            ],
          ),
        ),
      );
    }

    if (_currentPosition == null) {
      return const Center(
        child: Text('Location is not available.'),
      );
    }

    // Sort the bookshops by distance from the current position.
    final sortedBookshops = List<Bookshop>.from(
      abbassiaBookshops,
    );

    sortedBookshops.sort(
      (a, b) => _calculateDistance(a).compareTo(
        _calculateDistance(b),
      ),
    );

    return Column(
      children: [
        // Warning for approximate location.
        if (!hasPreciseLocation)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.orange.withValues(alpha: 0.15),
            child: const Text(
              'You are using approximate location. '
              'Enable precise location to check in at bookshops.',
              textAlign: TextAlign.center,
            ),
          ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.my_location),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Showing bookshops nearest to your current location.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            itemCount: sortedBookshops.length,
            itemBuilder: (context, index) {
              final shop = sortedBookshops[index];

              final distance = _calculateDistance(shop);

              final bool canCheckIn =
                  hasPreciseLocation && distance <= 100;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.store),
                        ),
                        title: Text(
                          shop.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(shop.address),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatDistance(distance),
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      if (canCheckIn) ...[
                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _checkIn(shop),
                            icon: const Icon(Icons.check_circle),
                            label: const Text('Check In'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}