import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../game/engine.dart';

const String kSupabaseUrl = 'https://aqnswtejqemspkwcwepm.supabase.co';
const String kSupabaseKey = 'sb_publishable_xXhgZ46tJLw-JmqrZsewvg_nrNs8DJ9';

class RoomException implements Exception {
  RoomException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The room service could not be reached at all: no network, no DNS answer, or
/// the server is down. Callers say that plainly instead of a generic error.
class RoomDown implements Exception {
  const RoomDown();
  @override
  String toString() => 'room service unreachable';
}

/// One jsonb state per room, polled over the Supabase REST API.
class RoomApi {
  RoomApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Map<String, String> get _headers => {
        'apikey': kSupabaseKey,
        'Authorization': 'Bearer $kSupabaseKey',
        'Content-Type': 'application/json',
        'Prefer': 'return=representation',
      };

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$kSupabaseUrl/rest/v1/$path').replace(queryParameters: query);

  /// One request, bounded in time, with every transport failure turned into
  /// [RoomDown] so the UI can say the online part is down.
  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 8));
    } catch (_) {
      throw const RoomDown();
    }
  }

  static String newCode() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(4, (_) => alphabet[r.nextInt(alphabet.length)]).join();
  }

  Future<Map<String, dynamic>?> fetch(String code) async {
    final res = await _send(() =>
        _client.get(_uri('rooms', {'code': 'eq.$code', 'select': 'code,state,version'}), headers: _headers));
    if (res.statusCode >= 500) throw const RoomDown();
    if (res.statusCode != 200) throw RoomException('network');
    final list = jsonDecode(res.body) as List;
    if (list.isEmpty) return null;
    return (list.first as Map).cast<String, dynamic>();
  }

  Future<void> create(String code, Map<String, dynamic> state) async {
    final res = await _send(() => _client.post(_uri('rooms'), headers: _headers,
        body: jsonEncode({'code': code, 'state': state, 'version': 1})));
    if (res.statusCode >= 500) throw const RoomDown();
    if (res.statusCode >= 300) throw RoomException('create');
  }

  Future<Map<String, dynamic>> update(String code, Map<String, dynamic> state, int version) async {
    final res = await _send(() => _client.patch(_uri('rooms', {'code': 'eq.$code'}), headers: _headers,
        body: jsonEncode({'state': state, 'version': version + 1, 'updated_at': DateTime.now().toUtc().toIso8601String()})));
    if (res.statusCode >= 500) throw const RoomDown();
    if (res.statusCode >= 300) throw RoomException('update');
    final list = jsonDecode(res.body);
    if (list is List && list.isNotEmpty) return (list.first as Map).cast<String, dynamic>();
    return {'version': version + 1, 'state': state};
  }
}

class RoomPlayer {
  RoomPlayer({required this.id, required this.name, required this.seat, required this.ready});
  final String id;
  final String name;
  final int seat;
  bool ready;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'seat': seat, 'ready': ready};
  static RoomPlayer fromJson(Map<String, dynamic> j) => RoomPlayer(
        id: j['id'] as String,
        name: j['name'] as String,
        seat: j['seat'] as int,
        ready: j['ready'] as bool? ?? false,
      );
}

List<List<int>> _encodeTiles(List<Tile> tiles) => tiles.map((t) => [t.a, t.b]).toList();
List<Tile> _decodeTiles(dynamic raw) => (raw as List).map((e) => Tile((e as List)[0] as int, e[1] as int)).toList();

class OnlineRoom extends ChangeNotifier {
  OnlineRoom({required this.code, required this.myId, required this.myName});

  final String code;
  final String myId;
  final String myName;

  final RoomApi api = RoomApi();
  Timer? _timer;
  Map<String, dynamic> state = {};
  int version = 0;
  String? error;
  bool disposed = false;
  /// True while the room service cannot be reached; the screens say so.
  bool serverDown = false;
  DateTime _lastPush = DateTime.fromMillisecondsSinceEpoch(0);

  List<RoomPlayer> get players => (state['players'] as List? ?? [])
      .map((e) => RoomPlayer.fromJson((e as Map).cast<String, dynamic>()))
      .toList();
  bool get isHost => state['host'] == myId;
  int get maxPlayers => state['maxPlayers'] as int? ?? 4;
  bool get teamsMode => state['teams'] as bool? ?? false;

  GameMode get mode => state['mode'] == 'block' ? GameMode.block : GameMode.draw;
  String get status => state['status'] as String? ?? 'lobby';
  RoomPlayer? get me {
    for (final p in players) {
      if (p.id == myId) return p;
    }
    return null;
  }

  int get mySeat => me?.seat ?? 0;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 1300), (_) => refresh());
  }

  @override
  void dispose() {
    disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  Future<void> refresh() async {
    try {
      final row = await api.fetch(code);
      if (serverDown) {
        serverDown = false;
        if (!disposed) notifyListeners();
      }
      if (row == null) {
        error = 'gone';
        if (!disposed) notifyListeners();
        return;
      }
      if (DateTime.now().difference(_lastPush).inMilliseconds < 900) return;
      version = row['version'] as int? ?? version;
      state = (row['state'] as Map).cast<String, dynamic>();
      if (!disposed) notifyListeners();
    } on RoomDown {
      if (!serverDown) {
        serverDown = true;
        if (!disposed) notifyListeners();
      }
    } catch (_) {
      // keep the last good state, next poll retries
    }
  }

  Future<void> _push() async {
    _lastPush = DateTime.now();
    try {
      final row = await api.update(code, state, version);
      version = row['version'] as int? ?? version + 1;
      final confirmed = row['state'];
      if (confirmed is Map) state = confirmed.cast<String, dynamic>();
      serverDown = false;
    } on RoomDown {
      serverDown = true;
      error = 'down';
    } catch (_) {
      error = 'update';
    } finally {
      _lastPush = DateTime.now();
      if (!disposed) notifyListeners();
    }
  }

  static Map<String, dynamic> initialState(String hostId, String hostName) => {
        'status': 'lobby',
        'host': hostId,
        'maxPlayers': 4,
        'teams': false,
        'mode': 'draw',
        'round': 1,
        'players': [
          {'id': hostId, 'name': hostName, 'seat': 0, 'ready': true}
        ],
        'hands': <String, dynamic>{},
        'chain': <dynamic>[],
        'boneyard': <dynamic>[],
        'scores': {hostId: 0},
      };

  Future<void> toggleReady() async {
    final list = players;
    for (final p in list) {
      if (p.id == myId) p.ready = !p.ready;
    }
    state['players'] = list.map((p) => p.toJson()).toList();
    await _push();
  }

  Future<void> setMaxPlayers(int value) async {
    if (!isHost) return;
    // Never seat fewer players than are already in the room.
    if (value < players.length) return;
    state['maxPlayers'] = value;
    await _push();
  }

  Future<void> setMode(GameMode value) async {
    if (!isHost) return;
    state['mode'] = value == GameMode.block ? 'block' : 'draw';
    version++;
    await api.update(code, state, version);
    notifyListeners();
  }

  Future<void> setTeams(bool value) async {
    if (!isHost) return;
    state['teams'] = value;
    await _push();
  }

  Future<void> startGame() async {
    final seats = players.where((p) => p.seat < maxPlayers).toList()..sort((a, b) => a.seat.compareTo(b.seat));
    final enginePlayers = [
      for (final p in seats) Player(name: p.name, isBot: false, team: teamsMode ? (p.seat.isEven ? 1 : 2) : 0),
    ];
    final engine = GameEngine(players: enginePlayers, targetScore: 100, mode: mode);
    engine.startRound();
    state['status'] = 'playing';
    state['round'] = engine.round;
    state['chain'] = <dynamic>[];
    state['boneyard'] = _encodeTiles(engine.boneyard);
    state['hands'] = {
      for (var i = 0; i < seats.length; i++) seats[i].id: _encodeTiles(enginePlayers[i].hand),
    };
    state['scores'] = {for (final p in seats) p.id: 0};
    state['turn'] = engine.current;
    state['passes'] = 0;
    state['order'] = seats.map((p) => p.id).toList();
    await _push();
  }

  List<Tile> get myHand {
    final raw = (state['hands'] as Map?)?[myId];
    return raw == null ? const [] : _decodeTiles(raw);
  }

  List<Tile> get chain => _decodeTiles(state['chain'] ?? <dynamic>[]);
  int get boneyardCount => (state['boneyard'] as List?)?.length ?? 0;
  int get turn => state['turn'] as int? ?? 0;
  bool get isMyTurn {
    final order = (state['order'] as List?)?.cast<String>() ?? const <String>[];
    if (turn >= order.length) return false;
    return order[turn] == myId;
  }

  int scoreOf(String id) => (state['scores'] as Map?)?[id] as int? ?? 0;

  int handCountOf(String id) {
    final raw = (state['hands'] as Map?)?[id];
    return raw is List ? raw.length : 0;
  }

  Map<String, dynamic>? get lastRound => (state['lastRound'] as Map?)?.cast<String, dynamic>();

  bool canPlay(Tile t) {
    final c = chain;
    if (c.isEmpty) return true;
    return t.matchesValue(c.first.a) || t.matchesValue(c.last.b);
  }

  Future<void> play(Tile tile, {required bool left}) async {
    if (!isMyTurn || status != 'playing') return;
    final c = chain;
    if (c.isNotEmpty && !canPlay(tile)) return;
    final hand = List<Tile>.from(myHand)..removeWhere((t) => t.a == tile.a && t.b == tile.b);
    if (c.isEmpty) {
      c.add(tile);
    } else if (left) {
      c.insert(0, tile.b == c.first.a ? tile : tile.flipped());
    } else {
      c.add(tile.a == c.last.b ? tile : tile.flipped());
    }
    state['chain'] = _encodeTiles(c);
    (state['hands'] as Map)[myId] = _encodeTiles(hand);
    state['passes'] = 0;
    if (hand.isEmpty) {
      _finishRound(blocked: false);
    } else {
      state['turn'] = (turn + 1) % players.length;
    }
    await _push();
  }

  Future<void> draw() async {
    if (!isMyTurn || status != 'playing') return;
    final pile = _decodeTiles(state['boneyard'] ?? <dynamic>[]);
    if (pile.isEmpty) return;
    final taken = pile.removeLast();
    final hand = List<Tile>.from(myHand)..add(taken);
    (state['hands'] as Map)[myId] = _encodeTiles(hand);
    state['boneyard'] = _encodeTiles(pile);
    await _push();
  }

  Future<void> pass() async {
    if (!isMyTurn || status != 'playing') return;
    final passes = (state['passes'] as int? ?? 0) + 1;
    state['passes'] = passes;
    if (passes >= players.length) {
      _finishRound(blocked: true);
    } else {
      state['turn'] = (turn + 1) % players.length;
    }
    await _push();
  }

  void _finishRound({required bool blocked}) {
    final order = ((state['order'] as List?) ?? <dynamic>[]).cast<String>();
    final hands = (state['hands'] as Map?) ?? <String, dynamic>{};
    var winner = 0;
    var best = 1 << 30;
    for (var i = 0; i < order.length; i++) {
      final pips = _decodeTiles(hands[order[i]] ?? <dynamic>[]).fold(0, (s, t) => s + t.pips);
      if (blocked ? pips < best : pips == 0) {
        best = pips;
        winner = i;
      }
    }
    final scores = ((state['scores'] as Map?) ?? <String, dynamic>{}).cast<String, dynamic>();
    var points = 0;
    for (var i = 0; i < order.length; i++) {
      if (i == winner) continue;
      if (teamsMode && (i.isEven == winner.isEven)) continue;
      points += _decodeTiles(hands[order[i]] ?? <dynamic>[]).fold(0, (s, t) => s + t.pips);
    }
    final wId = order.isEmpty ? myId : order[winner];
    scores[wId] = (scores[wId] as int? ?? 0) + points;
    state['scores'] = scores;
    state['status'] = 'finished';
    state['lastRound'] = {
      'winner': wId,
      'points': points,
      'blocked': blocked,
      'scores': scores,
      'matchOver': (scores[wId] as int? ?? 0) >= 100,
    };
  }
}
