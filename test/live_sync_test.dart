import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/data/room_service.dart';

/// Talks to the real room service the app ships with: two clients, one room.
void main() {
  test('two clients sync through the live room service', () async {
    final host = RoomApi();
    final guest = RoomApi();

    var code = RoomApi.newCode();
    var guard = 0;
    while (await host.fetch(code) != null && guard++ < 8) {
      code = RoomApi.newCode();
    }

    await host.create(code, OnlineRoom.initialState('h1', 'Host'));

    final joined = await guest.fetch(code);
    expect(joined, isNotNull, reason: 'the room the host created is readable');
    final joinState = (joined!['state'] as Map).cast<String, dynamic>();
    expect(joinState['players'], hasLength(1));
    expect(joinState['status'], 'lobby');

    // Guest seats itself.
    (joinState['players'] as List).add({'id': 'g1', 'name': 'Guest', 'seat': 1, 'ready': false});
    final afterJoin = await guest.update(code, joinState, joined['version'] as int);
    expect(afterJoin['version'], greaterThan(joined['version'] as int));

    // Host sees the guest.
    final hostView = await host.fetch(code);
    final hostState = (hostView!['state'] as Map).cast<String, dynamic>();
    final ids = (hostState['players'] as List).map((p) => (p as Map)['id']).toList();
    expect(ids, containsAll(<String>['h1', 'g1']));

    // Host starts the game; the guest sees the dealt state.
    hostState['status'] = 'playing';
    hostState['chain'] = [
      [6, 6],
      [6, 3],
    ];
    hostState['turn'] = 0;
    await host.update(code, hostState, hostView['version'] as int);

    final guestView = await guest.fetch(code);
    final seen = (guestView!['state'] as Map).cast<String, dynamic>();
    expect(seen['status'], 'playing');
    expect(seen['chain'], hasLength(2));
    expect(guestView['version'], greaterThan(afterJoin['version'] as int));
  }, timeout: const Timeout(Duration(seconds: 90)));
}
