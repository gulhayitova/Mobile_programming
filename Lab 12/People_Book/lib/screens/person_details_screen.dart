import 'package:flutter/material.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});
  final Person person;

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final b = person.birthday;
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [FavouriteStar(person: person)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipOval(
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const SizedBox(width: 160, height: 160, child: Icon(Icons.person, size: 80)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(person.fullName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ListTile(leading: const Icon(Icons.email), title: Text(person.email)),
          ListTile(leading: const Icon(Icons.phone), title: Text(person.phone)),
          ListTile(
            leading: const Icon(Icons.home),
            title: Text('${person.city}, ${person.country}'),
            subtitle: Text('Postcode ${person.postcode}'),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text('${b.year}-${_two(b.month)}-${_two(b.day)}'),
            subtitle: Text('${person.age} years old'),
          ),
          ListTile(
            leading: const Icon(Icons.place),
            title: Text('${person.latitude}, ${person.longitude}'),
          ),
        ],
      ),
    );
  }
}
