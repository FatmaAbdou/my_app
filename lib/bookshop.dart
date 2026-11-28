class Bookshop {
  final String name;
  final String address;
  final double latitude;
  final double longitude;

  const Bookshop({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
  });
}

// Bookshops in Abbassia, Cairo.
// Coordinates are approximate sample pins. Verify them on a map
// before relying on the 100-metre check-in feature.
const List<Bookshop> abbassiaBookshops = [
  Bookshop(
    name: 'Dar El Mohandeseen',
    address: '8A El Sarayat St., near Ain Shams Faculty of Engineering',
    latitude: 30.0775,
    longitude: 31.2850,
  ),
  Bookshop(
    name: 'Dar El Shark',
    address: '80 Abbassia Street',
    latitude: 30.0730,
    longitude: 31.2790,
  ),
  Bookshop(
    name: 'El Sokarya Book Shop',
    address: 'El Zaafaran Market, behind Faculty of Law',
    latitude: 30.0760,
    longitude: 31.2860,
  ),
  Bookshop(
    name: 'Dar El Qods',
    address: '5 El Fardous Square, extension of Ahmed Said Street',
    latitude: 30.0690,
    longitude: 31.2750,
  ),
  Bookshop(
    name: 'El Marwa Medical Books',
    address: '81 Gharb El Qoshlaq Street',
    latitude: 30.0730,
    longitude: 31.2810,
  ),
];