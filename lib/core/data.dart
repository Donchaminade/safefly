/// Local mock catalogue. No network, no backend.
library;

enum Vertical { hotels, flights, cars, attractions }

extension VerticalX on Vertical {
  String get label => const ['Hotels', 'Flights', 'Car Rentals', 'Attractions'][index];
  String get button => const ['Search Hotels', 'Search Flights', 'Search Cars', 'Search Attractions'][index];
}

class Destination {
  const Destination(this.id, this.city, this.country, this.image, this.from, {this.blurb = ''});
  final String id;
  final String city;
  final String country;
  final String image;
  final int from;
  final String blurb;
  String get label => '$city, $country';
}

const destinations = [
  Destination('dubai', 'Dubai', 'United Arab Emirates', 'assets/img/dubai.jpg', 124, blurb: 'Skyline, desert and beach clubs'),
  Destination('paris', 'Paris', 'France', 'assets/img/paris.jpg', 98, blurb: 'Seine walks, cafés and museums'),
  Destination('tokyo', 'Tokyo', 'Japan', 'assets/img/tokyo.jpg', 112, blurb: 'Neon nights and quiet temples'),
  Destination('santorini', 'Santorini', 'Greece', 'assets/img/santorini.jpg', 136, blurb: 'Blue domes over the caldera'),
  Destination('bali', 'Bali', 'Indonesia', 'assets/img/bali.jpg', 64, blurb: 'Temples, rice terraces and surf'),
  Destination('maldives', 'Malé', 'Maldives', 'assets/img/maldives.jpg', 210, blurb: 'Overwater villas and reefs'),
  Destination('london', 'London', 'United Kingdom', 'assets/img/london.jpg', 118, blurb: 'Royal parks and West End shows'),
  Destination('rome', 'Rome', 'Italy', 'assets/img/rome.jpg', 92, blurb: 'Ancient history at every corner'),
  Destination('newyork', 'New York', 'United States', 'assets/img/newyork.jpg', 149, blurb: 'The city that never sleeps'),
];

Destination destById(String id) => destinations.firstWhere((d) => d.id == id, orElse: () => destinations.first);

class Room {
  const Room(this.name, this.beds, this.image, this.price, {this.guests = 2, this.size = 42});
  final String name;
  final String beds;
  final String image;
  final int price;
  final int guests;
  final int size;
}

class Stay {
  const Stay({
    required this.id,
    required this.name,
    required this.dest,
    required this.area,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.images,
    required this.rooms,
    this.verdict = 'Excellent',
    this.amenities = const ['Free WiFi', 'Pool', 'Gym', 'Parking', 'Spa', 'Restaurant', 'Bar', 'Airport shuttle', 'Beach access', 'Kids club', 'Room service', 'Laundry'],
    this.about = '',
  });
  final String id;
  final String name;
  final String dest;
  final String area;
  final double rating;
  final int reviews;
  final int price;
  final List<String> images;
  final List<Room> rooms;
  final String verdict;
  final List<String> amenities;
  final String about;
  String get cover => images.first;
}

const _gallery = [
  'assets/img/g6.jpg', 'assets/img/villa.jpg', 'assets/img/g10.jpg', 'assets/img/g4.jpg', 'assets/img/g5.jpg', 'assets/img/g8.jpg',
  'assets/img/g2.jpg', 'assets/img/burj.jpg', 'assets/img/marina1.jpg', 'assets/img/room.jpg', 'assets/img/g11.jpg', 'assets/img/g12.jpg',
];

List<String> _g(List<String> names) => [for (final n in names) 'assets/img/$n.jpg'];

const _rooms = [
  Room('Deluxe Room', '1 King Bed', 'assets/img/g8.jpg', 412),
  Room('Ocean View Suite', '1 King Bed · Balcony', 'assets/img/g12.jpg', 568, size: 64),
  Room('Family Room', '2 Queen Beds', 'assets/img/g11.jpg', 489, guests: 4, size: 58),
];

final stays = [
  Stay(id: 'atlantis', name: 'Atlantis The Royal', dest: 'dubai', area: 'Dubai, United Arab Emirates', rating: 4.8, reviews: 24845, price: 412, images: _gallery, rooms: _rooms,
      about: 'Ultra-luxury resort on Palm Jumeirah with sky pools, beach villas and 17 restaurants.'),
  Stay(id: 'marina', name: 'Marina Bay Residence', dest: 'dubai', area: 'Dubai Marina, UAE', rating: 4.6, reviews: 9812, price: 238, images: _g(['marina2', 'marina3', 'marina1', 'dubai', 'g12', 'g8', 'g11', 'room']), rooms: _rooms, verdict: 'Very good',
      about: 'Modern apartments over the marina, 3 minutes from the beach and the tram.'),
  Stay(id: 'desert', name: 'Al Wadi Desert Camp', dest: 'dubai', area: 'Ras Al Khaimah, UAE', rating: 4.7, reviews: 3120, price: 319, images: _g(['dune2', 'camp1', 'dune3', 'camp2', 'g11', 'room']), rooms: _rooms,
      about: 'Private pool tents in the dunes with sunset camel rides.'),
  Stay(id: 'seine', name: 'Hôtel Rive Seine', dest: 'paris', area: 'Paris, France', rating: 4.7, reviews: 6230, price: 286, images: _g(['paris4', 'paris3', 'paris5', 'paris', 'paris2', 'g11', 'room']), rooms: _rooms,
      about: 'Boutique hotel on the left bank with Eiffel Tower views from the top floors.'),
  Stay(id: 'shibuya', name: 'Shibuya Sky Hotel', dest: 'tokyo', area: 'Tokyo, Japan', rating: 4.6, reviews: 8104, price: 198, images: _g(['tokyo2', 'tokyo3', 'tokyo4', 'tokyo', 'g12', 'g8']), rooms: _rooms, verdict: 'Very good',
      about: 'High-rise rooms above the scramble crossing, onsen on the 30th floor.'),
  Stay(id: 'caldera', name: 'Caldera Cave Suites', dest: 'santorini', area: 'Oia, Santorini, Greece', rating: 4.9, reviews: 2210, price: 455, images: _g(['sant2', 'sant3', 'santorini', 'sant4', 'g12', 'room']), rooms: _rooms, verdict: 'Exceptional',
      about: 'Whitewashed cave suites with private plunge pools facing the sunset.'),
  Stay(id: 'ubud', name: 'Ubud Jungle Villas', dest: 'bali', area: 'Ubud, Bali, Indonesia', rating: 4.8, reviews: 5400, price: 142, images: _g(['bali3', 'g7', 'bali2', 'bali4', 'bali', 'g5', 'g11']), rooms: _rooms,
      about: 'Villas over the jungle canopy with infinity pools and daily yoga.'),
  Stay(id: 'lagoon', name: 'Lagoon Water Villas', dest: 'maldives', area: 'North Malé Atoll, Maldives', rating: 4.9, reviews: 1980, price: 690, images: _g(['mald2', 'mald3', 'mald4', 'maldives', 'g12', 'g8']), rooms: _rooms, verdict: 'Exceptional',
      about: 'Overwater villas with glass floors and a house reef at your ladder.'),
];

Stay stayById(String id) => stays.firstWhere((s) => s.id == id, orElse: () => stays.first);

/// Generic bookable item for Flights / Car Rentals / Attractions.
class Offer {
  const Offer({required this.id, required this.kind, required this.title, required this.subtitle, required this.image, required this.price, required this.unit, required this.rating, required this.reviews, required this.facts, this.about = '', this.gallery = const []});
  final List<String> gallery;
  final String id;
  final Vertical kind;
  final String title;
  final String subtitle;
  final String image;
  final int price;
  final String unit;
  final double rating;
  final int reviews;
  final List<(String, String)> facts; // (label, value)
  final String about;
}

List<Offer> flightsFor(String from, String to) {
  final d = destById(to);
  const airlines = [('Emirates', '07:40', '14:55', '6h 15m', 'Non-stop'), ('Air France', '10:05', '19:30', '8h 25m', '1 stop · CDG'), ('Turkish Airlines', '13:20', '23:10', '8h 50m', '1 stop · IST'), ('Ethiopian', '22:15', '09:05', '9h 50m', '1 stop · ADD')];
  return [
    for (var i = 0; i < airlines.length; i++)
      Offer(
        id: 'fl-$to-$i',
        kind: Vertical.flights,
        title: '${airlines[i].$1} · $from → ${d.city}',
        subtitle: '${airlines[i].$2} – ${airlines[i].$3} · ${airlines[i].$4} · ${airlines[i].$5}',
        image: 'assets/img/plane.jpg',
        price: d.from * 3 + 140 + i * 37,
        unit: 'person',
        rating: 4.7 - i * 0.1,
        reviews: 5120 - i * 830,
        facts: [('Depart', airlines[i].$2), ('Arrive', airlines[i].$3), ('Duration', airlines[i].$4), ('Cabin', 'Economy'), ('Bag', '23 kg'), ('Seat', 'Choose later')],
        gallery: cityGallery(to),
        about: 'Round trip, ${airlines[i].$5.toLowerCase()}. Meal and 23 kg checked bag included. Free change up to 24 h before departure.',
      ),
  ];
}

List<Offer> carsIn(String dest) {
  final d = destById(dest);
  const cars = [('Ford Mustang GT', 'assets/img/car1.jpg', 89, 'Automatic · 4 seats · Petrol'), ('Porsche Panamera', 'assets/img/car2.jpg', 164, 'Automatic · 4 seats · Hybrid'), ('Fiat 500', 'assets/img/car3.jpg', 32, 'Manual · 4 seats · Petrol')];
  return [
    for (var i = 0; i < cars.length; i++)
      Offer(
        id: 'car-$dest-$i',
        kind: Vertical.cars,
        title: cars[i].$1,
        subtitle: '${cars[i].$4} · ${d.city}',
        image: cars[i].$2,
        price: cars[i].$3,
        unit: 'day',
        rating: 4.8 - i * 0.15,
        reviews: 1420 - i * 300,
        facts: [('Gearbox', cars[i].$4.split(' · ')[0]), ('Seats', '4'), ('Fuel', cars[i].$4.split(' · ')[2]), ('Mileage', 'Unlimited'), ('Pick-up', '${d.city} Airport'), ('Insurance', 'Included')],
        gallery: cityGallery(dest),
        about: 'Free cancellation up to 48 h before pick-up. Full-to-full fuel policy.',
      ),
  ];
}

String _cityAlt(String dest) => switch (dest) {
      'tokyo' => 'assets/img/tokyo3.jpg', 'santorini' => 'assets/img/sant2.jpg', 'bali' => 'assets/img/bali3.jpg', 'maldives' => 'assets/img/mald3.jpg',
      _ => destById(dest).image,
    };

List<String> cityGallery(String dest) => switch (dest) {
      'dubai' => _g(['dubai', 'marina2', 'burj']), 'paris' => _g(['paris', 'paris4', 'paris3']), 'tokyo' => _g(['tokyo', 'tokyo2', 'tokyo3']),
      'santorini' => _g(['santorini', 'sant2', 'sant3']), 'bali' => _g(['bali', 'bali3', 'bali2']), 'maldives' => _g(['maldives', 'mald2', 'mald3']),
      _ => [destById(dest).image],
    };

List<Offer> attractionsIn(String dest) {
  final d = destById(dest);
  final items = switch (dest) {
    'dubai' => [('Burj Khalifa: At the Top', 'assets/img/burj.jpg', 45), ('Desert Safari with BBQ', 'assets/img/dune2.jpg', 59), ('Marina Yacht Cruise', 'assets/img/marina2.jpg', 72)],
    'paris' => [('Louvre Museum Priority Entry', 'assets/img/louvre.jpg', 22), ('Seine Dinner Cruise', 'assets/img/paris.jpg', 89), ('Paris from Above Tour', 'assets/img/paris5.jpg', 65)],
    _ => [('${d.city} Highlights Walking Tour', d.image, 29), ('Sunset Views Tour', _cityAlt(dest), 54), ('Local Food Tasting', cityGallery(dest).last, 38)],
  };
  return [
    for (var i = 0; i < items.length; i++)
      Offer(
        id: 'att-$dest-$i',
        kind: Vertical.attractions,
        title: items[i].$1,
        subtitle: '${d.city} · ${['2–3 hours', '6 hours', '3 hours'][i]} · Skip the line',
        image: items[i].$2,
        price: items[i].$3,
        unit: 'person',
        rating: 4.8 - i * 0.1,
        reviews: 12040 - i * 3100,
        facts: [('Duration', ['2–3 hours', '6 hours', '3 hours'][i]), ('Language', 'English, French'), ('Ticket', 'Mobile'), ('Group', 'Max 12'), ('Pick-up', i == 1 ? 'Hotel' : 'Meeting point'), ('Cancel', 'Free 24 h')],
        gallery: cityGallery(dest),
        about: 'Instant confirmation. Show your mobile ticket at the entrance.',
      ),
  ];
}

const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String fmtDay(DateTime d) => '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
String fmtRange(DateTime a, DateTime b) => '${fmtDay(a)} – ${fmtDay(b)}';

String money(num v, String currency) {
  final rate = switch (currency) { 'EUR' => 0.92, 'XOF' => 605.0, 'GBP' => 0.79, _ => 1.0 };
  final x = (v * rate).round();
  final s = x.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return switch (currency) { 'EUR' => '€$s', 'XOF' => '$s F', 'GBP' => '£$s', _ => '\$$s' };
}

String thousands(int v) => v.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
