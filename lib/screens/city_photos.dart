import 'package:material_ui/material_ui.dart';

import 'city_lights.dart';
import 'links.dart';
import 'page_layout.dart';

/// A real photo of a place, with the credit that its licence asks for.
class CityPhoto {
  const CityPhoto({
    required this.asset,
    required this.title,
    required this.author,
    required this.license,
    required this.licenseLink,
    required this.source,
  });

  final String asset;
  final String title;
  final String author;
  final String license;
  final String licenseLink;
  final String source;
}

const headerPhoto = CityPhoto(
  asset: 'assets/photos/header.jpg',
  title: 'Manila Sunset from C5',
  author: 'Keiko57',
  license: 'CC BY-SA 4.0',
  licenseLink: 'https://creativecommons.org/licenses/by-sa/4.0/',
  source: 'https://commons.wikimedia.org/wiki/File:Manila_Sunset_from_C5.jpg',
);

const cityPhotos = {
  'Manila': CityPhoto(
    asset: 'assets/photos/manila.jpg',
    title: 'Manila Sunrise (travel oriented) - Flickr',
    author: 'travel oriented',
    license: 'CC BY-SA 2.0',
    licenseLink: 'https://creativecommons.org/licenses/by-sa/2.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Manila_Sunrise_(travel_oriented)_-_Flickr.jpg',
  ),
  'Quezon City': CityPhoto(
    asset: 'assets/photos/quezon_city.jpg',
    title: 'QC Diliman from air (Quezon City; 04-22-2024)',
    author: 'Patrickroque01',
    license: 'CC BY-SA 4.0',
    licenseLink: 'https://creativecommons.org/licenses/by-sa/4.0/',
    source: 'https://commons.wikimedia.org/wiki/File:QC_Diliman_from_air_(Quezon_City;_04-22-2024).jpg',
  ),
  'Baguio': CityPhoto(
    asset: 'assets/photos/baguio.jpg',
    title: 'View of Baguio City from Quezon Hill at Night, Nov 2026 (1)',
    author: 'Ralff Nestor Nacor',
    license: 'CC BY-SA 4.0',
    licenseLink: 'https://creativecommons.org/licenses/by-sa/4.0/',
    source: 'https://commons.wikimedia.org/wiki/File:View_of_Baguio_City_from_Quezon_Hill_at_Night,_Nov_2026_(1).jpg',
  ),
  'Los Baños': CityPhoto(
    asset: 'assets/photos/los_banos.jpg',
    title: 'Mount Makiling in Los Banos',
    author: 'Florante A. Cruz',
    license: 'CC BY-SA 4.0',
    licenseLink: 'https://creativecommons.org/licenses/by-sa/4.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Mount_Makiling_in_Los_Banos.jpg',
  ),
  'Cebu City': CityPhoto(
    asset: 'assets/photos/cebu_city.jpg',
    title: 'Cebu city skyline 2025',
    author: 'DisRaptor18',
    license: 'CC0',
    licenseLink: 'https://creativecommons.org/publicdomain/zero/1.0/',
    source:
        'https://commons.wikimedia.org/wiki/File:Cebu_city_skyline_2025.jpg',
  ),
  'Davao City': CityPhoto(
    asset: 'assets/photos/davao_city.jpg',
    title: 'Davao City skyline 02',
    author: 'Teemu Väisänen',
    license: 'CC BY-SA 4.0',
    licenseLink: 'https://creativecommons.org/licenses/by-sa/4.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Davao_City_skyline_02.jpg',
  ),
  'Iloilo City': CityPhoto(
    asset: 'assets/photos/iloilo_city.jpg',
    title: 'Iloilo River Esplanade Sunrise',
    author: 'Johngaje92',
    license: 'CC BY-SA 4.0',
    licenseLink: 'https://creativecommons.org/licenses/by-sa/4.0/',
    source: 'https://commons.wikimedia.org/wiki/File:Iloilo_River_Esplanade_Sunrise.jpg',
  ),
};

/// Shows a photo. If it does not load, it shows the drawn city lights.
class CityPhotoView extends StatelessWidget {
  const CityPhotoView({
    super.key,
    required this.photo,
    required this.height,
    this.scene = Scene.city,
    this.seed = 7,
  });

  final CityPhoto? photo;
  final double height;
  final Scene scene;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final drawn = CityLights(height: height, scene: scene, seed: seed);
    final photo = this.photo;
    if (photo == null) return drawn;
    return Image.asset(
      photo.asset,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => drawn,
    );
  }
}

class PhotoCreditsScreen extends StatelessWidget {
  const PhotoCreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Photo credits')),
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'The city photos are from Wikimedia Commons. They were cropped '
                'and made smaller, and keep the licence of the original. The '
                'authors do not endorse this app.',
              ),
              const SizedBox(height: 8),
              CardGrid(
                cards: [
                  for (final photo in [headerPhoto, ...cityPhotos.values])
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CityPhotoView(photo: photo, height: 120),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  photo.title,
                                  style: theme.textTheme.titleSmall,
                                ),
                                Text('By ${photo.author}'),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    TextButton(
                                      onPressed: () =>
                                          openLink(context, photo.licenseLink),
                                      child: Text(photo.license),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          openLink(context, photo.source),
                                      child: const Text('Original photo'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
