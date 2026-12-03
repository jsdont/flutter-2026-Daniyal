import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});
  bool fail;
  final Duration delay;
  final _users = [demoUser(1, 'Leanne Graham'), demoUser(2, 'Ervin Howell')];

  static User demoUser(int id, String name) => User(
    id: id,
    name: name,
    username: name.split(' ').first,
    email: 'user$id@example.org',
    phone: '+7 700 000 000$id',
    website: 'example.org',
    address: Address(
      street: 'Market St',
      suite: '1',
      city: id == 1 ? 'Gwenborough' : 'Wisokyburgh',
      zipcode: '10000',
      geo: const Geo(lat: -37.3159, lng: 81.1496),
    ),
    company: (name: 'Studio', catchPhrase: 'Make things', bs: 'design'),
  );

  Future<void> _check() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _check();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _check();
    return _users.firstWhere(
      (item) => item.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<User> create(User draft) async {
    await _check();
    final user = User.fromJson({...draft.toJson(), 'id': _users.length + 1});
    _users.add(user);
    return user;
  }

  @override
  void dispose() {}
}
