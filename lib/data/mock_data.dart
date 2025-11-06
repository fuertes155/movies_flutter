import '../models/movie.dart';

const _imgHerPoster =
    'https://i.pinimg.com/736x/08/e2/0a/08e20a64c91915aab28de24a2cd4d29c.jpg';
const _imgHerBackdrop =
    'https://images.unsplash.com/photo-1517602302552-471fe67acf66?w=780&h=440&fit=crop';
const _imgIrishPoster =
    'https://i.pinimg.com/736x/40/b7/09/40b7098a789015e955d9250ba70e8664.jpg';
const _imgIrishBackdrop =
    'https://images.unsplash.com/photo-1497032205916-ac775f0649ae?w=780&h=440&fit=crop';

final movies = <Movie>[
  Movie(
    id: 'her',
    title: 'Her',
    year: 2013,
    runtimeMinutes: 126,
    genres: const ['Drama', 'Romance', 'Sci‑Fi'],
    director: 'Spike Jonze',
    rating: 4.5,
    posterUrl: _imgHerPoster,
    posterAsset: 'assets/images/poster_her.jpg',
    backdropUrl: _imgHerBackdrop,
    summary:
        'En un futuro cercano, un escritor solitario desarrolla una relación improbable con un sistema operativo diseñado para satisfacer todas sus necesidades.',
    cast: const [
      CastMember(
        name: 'Joaquin Phoenix',
        avatarUrl:
            'https://images.unsplash.com/photo-1545996124-1b6bd3c9c4cc?w=80&h=80&fit=crop',
      ),
      CastMember(
        name: 'Scarlett Johansson',
        avatarUrl:
            'https://images.unsplash.com/photo-1549048590-f7c7010d5baf?w=80&h=80&fit=crop',
      ),
      CastMember(
        name: 'Rooney Mara',
        avatarUrl:
            'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=80&h=80&fit=crop',
      ),
      CastMember(
        name: 'Spike Jonze',
        avatarUrl:
            'https://images.unsplash.com/photo-1547425260-76bcadfb4f22?w=80&h=80&fit=crop',
      ),
    ],
  ),
  Movie(
    id: 'irishman',
    title: 'The Irishman',
    year: 2019,
    runtimeMinutes: 209,
    genres: const ['Crime', 'Drama'],
    director: 'Martin Scorsese',
    rating: 4.2,
    posterUrl: _imgIrishPoster,
    posterAsset: 'assets/images/poster_irishman.jpg',
    backdropUrl: _imgIrishBackdrop,
    summary:
        'Frank Sheeran recuerda su participación en el asesinato del líder sindical Jimmy Hoffa y sus vínculos con la mafia.',
    cast: const [
      CastMember(
        name: 'Robert De Niro',
        avatarUrl:
            'https://images.unsplash.com/photo-1541532713592-79a0317b6b77?w=80&h=80&fit=crop',
      ),
      CastMember(
        name: 'Al Pacino',
        avatarUrl:
            'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=80&h=80&fit=crop',
      ),
      CastMember(
        name: 'Joe Pesci',
        avatarUrl:
            'https://images.unsplash.com/photo-1521577352941-87a87a0c2d1d?w=80&h=80&fit=crop',
      ),
    ],
  ),
];