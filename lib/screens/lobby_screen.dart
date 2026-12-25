import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../i18n.dart';
import '../theme.dart';
import '../ui/common.dart';
import '../data/room_service.dart';
import '../game/engine.dart';
import 'online_board_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key, this.demoRoom});
  final OnlineRoom? demoRoom;

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController codeCtrl = TextEditingController();
  OnlineRoom? room;
  bool busy = false;
  bool _handedOff = false;
  String? errorKey;

  @override
  void initState() {
    super.initState();
    room = widget.demoRoom;
  }

  @override
  void dispose() {
    room?.dispose();
    nameCtrl.dispose();
    codeCtrl.dispose();
    super.dispose();
  }

  String get myName {
    final v = nameCtrl.text.trim();
    return v.isEmpty ? (S.isAr ? 'لاعب' : 'Player') : v;
  }

  Future<void> _create() async {
    setState(() {
      busy = true;
      errorKey = null;
    });
    try {
      final api = RoomApi();
      var code = RoomApi.newCode();
      for (var attempt = 0; attempt < 4; attempt++) {
        final existing = await api.fetch(code);
        if (existing != null) {
          code = RoomApi.newCode();
          continue;
        }
        final id = 'p${Random().nextInt(1 << 30)}';
        final state = OnlineRoom.initialState(id, myName);
        await api.create(code, state);
        final r = OnlineRoom(code: code, myId: id, myName: myName);
        await r.refresh();
        r.start();
        setState(() => room = r);
        return;
      }
      setState(() => errorKey = 'room');
    } on RoomDown {
      setState(() => errorKey = 'down');
    } catch (_) {
      setState(() => errorKey = 'network');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _join() async {
    final code = codeCtrl.text.trim().toUpperCase();
    if (code.length != 4) {
      setState(() => errorKey = 'code');
      return;
    }
    setState(() {
      busy = true;
      errorKey = null;
    });
    try {
      final api = RoomApi();
      final row = await api.fetch(code);
      if (row == null) {
        setState(() => errorKey = 'notfound');
        return;
      }
      final state = (row['state'] as Map).cast<String, dynamic>();
      final players = (state['players'] as List).cast<Map>();
      final maxPlayers = state['maxPlayers'] as int? ?? 4;
      if (players.length >= maxPlayers) {
        setState(() => errorKey = 'full');
        return;
      }
      final id = 'p${Random().nextInt(1 << 30)}';
      final seats = players.map((p) => p['seat'] as int).toSet();
      var seat = 0;
      while (seats.contains(seat) && seat < maxPlayers) {
        seat++;
      }
      players.add({'id': id, 'name': myName, 'seat': seat, 'ready': false});
      state['players'] = players;
      (state['scores'] as Map)[id] = 0;
      await api.update(code, state, row['version'] as int? ?? 1);
      final r = OnlineRoom(code: code, myId: id, myName: myName);
      await r.refresh();
      r.start();
      setState(() => room = r);
    } on RoomDown {
      setState(() => errorKey = 'down');
    } catch (_) {
      setState(() => errorKey = 'network');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _leave() {
    room?.dispose();
    setState(() => room = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: room == null ? _entry() : _lobby(room!),
          ),
        ),
      ),
    );
  }

  Widget _entry() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _RoundIcon(icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).maybePop()),
            const SizedBox(width: 12),
            Text(S.t('online'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
            const Spacer(),
            const LangPill(),
          ],
        ),
        const SizedBox(height: 26),
        Text(S.t('name'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, color: AppColors.muted)),
        const SizedBox(height: 8),
        _Field(controller: nameCtrl, hint: S.t('nameHint'), icon: Icons.person_rounded),
        const SizedBox(height: 26),
        _ActionCard(
          icon: Icons.add_circle_outline_rounded,
          title: S.isAr ? 'اعمل غرفة جديدة' : 'Create a room',
          subtitle: S.isAr ? 'هتطلعلك ٤ حروف تبعتهم لصحابك' : 'You get a 4-letter code to share',
          onTap: busy ? null : _create,
        ),
        const SizedBox(height: 18),
        Text(S.isAr ? 'أو ادخل بكود' : 'Or join with a code', style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, color: AppColors.muted)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _Field(
                controller: codeCtrl,
                hint: '4KQ7',
                icon: Icons.vpn_key_rounded,
                upper: true,
                maxLength: 4,
                latin: true,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: busy ? null : _join,
                child: Text(S.isAr ? 'دخول' : 'Join', style: TextStyle(fontFamily: AppFonts.body, fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink)),
              ),
            ),
          ],
        ),
        if (errorKey != null) ...[
          const SizedBox(height: 14),
          Text(_errorText(), style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, color: const Color(0xFFFF7A66))),
        ],
        const Spacer(),
        if (busy) Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ],
    );
  }

  String _errorText() {
    switch (errorKey) {
      case 'code':
        return S.isAr ? 'الكود ٤ حروف' : 'The code is 4 letters';
      case 'notfound':
        return S.isAr ? 'مفيش غرفة بالكود ده' : 'No room with that code';
      case 'full':
        return S.isAr ? 'الغرفة كاملة' : 'This room is full';
      case 'down':
        return S.isAr
            ? 'اللعب أونلاين واقف دلوقتي: السيرفر مش رادّ. اللعب الأوفلاين شغال عادي، جرّب أونلاين تاني بعد شوية.'
            : 'Online play is down right now: the server is not responding. Offline play still works, try online again later.';
      default:
        return S.isAr ? 'حصلت مشكلة في الاتصال، جرّب تاني' : 'Connection problem, try again';
    }
  }

  Widget _lobby(OnlineRoom r) {
    return AnimatedBuilder(
      animation: r,
      builder: (context, _) {
        final players = r.players;
        final started = r.status == 'playing';
        if (started && !_handedOff) {
          _handedOff = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              room = null; // the board screen owns the room from here
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => OnlineBoardScreen(room: r)),
              );
            }
          });
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (r.serverDown) const SizedBox(height: 4),
            if (r.serverDown) const RoomDownBanner(),
            Row(
              children: [
                _RoundIcon(icon: Icons.arrow_back_rounded, onTap: _leave),
                const SizedBox(width: 12),
                Text(S.t('room'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
                const Spacer(),
                const LangPill(),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(colors: [AppColors.surfaceHigh, AppColors.surface]),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.t('roomCode'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, color: AppColors.muted)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(r.code, style: latinStyle(40, weight: FontWeight.w800, spacing: 10)),
                      const SizedBox(width: 14),
                      GestureDetector(
                        onTap: () => Clipboard.setData(ClipboardData(text: r.code)),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: Icon(Icons.copy_rounded, size: 16, color: AppColors.text),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(S.t('share'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.42,
                children: [
                  for (var i = 0; i < r.maxPlayers; i++)
                    if (players.where((p) => p.seat == i).isNotEmpty)
                      _SeatCard(player: players.firstWhere((p) => p.seat == i), isMe: players.firstWhere((p) => p.seat == i).id == r.myId, isHost: players.firstWhere((p) => p.seat == i).id == r.state['host'])
                    else
                      const _EmptySeat(),
                ],
              ),
            ),
            Row(
              children: [
                Text(S.t('players'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 13, color: AppColors.muted)),
                const Spacer(),
                _Segmented(value: r.maxPlayers, options: const [2, 3, 4], onChanged: r.isHost ? (v) => r.setMaxPlayers(v) : null),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(S.t('gameMode'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 13, color: AppColors.muted)),
                const Spacer(),
                _ModeSegmented(value: r.mode, onChanged: r.isHost ? (m) => r.setMode(m) : null),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.t('teams'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 13.5, color: AppColors.text)),
                    const SizedBox(height: 2),
                    Text(S.t('teamsSub'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 11, color: AppColors.muted)),
                  ],
                ),
                const Spacer(),
                Switch(
                  value: r.teamsMode,
                  thumbColor: WidgetStateProperty.resolveWith(
                    (st) => st.contains(WidgetState.selected) ? AppColors.ink : Colors.white,
                  ),
                  trackColor: WidgetStateProperty.resolveWith(
                    (st) => st.contains(WidgetState.selected) ? AppColors.accent : Colors.black.withValues(alpha: 0.28),
                  ),
                  trackOutlineColor: WidgetStateProperty.all(Colors.white.withValues(alpha: 0.35)),
                  onChanged: r.isHost ? (v) => r.setTeams(v) : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: r.isHost && players.length >= 2 ? () => r.startGame() : null,
                child: Text(
                  r.isHost ? S.t('start') : S.t('waiting'),
                  style: TextStyle(fontFamily: AppFonts.body, fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.hint, required this.icon, this.upper = false, this.maxLength, this.latin = false});
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool upper;
  final int? maxLength;
  final bool latin;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
      child: TextField(
        controller: controller,
        maxLength: maxLength,
        textCapitalization: upper ? TextCapitalization.characters : TextCapitalization.words,
        style: latin ? latinStyle(18, weight: FontWeight.w700, spacing: 6) : TextStyle(fontFamily: AppFonts.body, fontSize: 15, color: AppColors.text),
        decoration: InputDecoration(
          counterText: '',
          hintText: hint,
          hintStyle: TextStyle(fontFamily: AppFonts.body, fontSize: 14, color: AppColors.muted),
          prefixIcon: Icon(icon, size: 18, color: AppColors.muted),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title, required this.subtitle, this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(colors: [AppColors.surfaceHigh, AppColors.surface]),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent),
              child: Icon(icon, size: 22, color: AppColors.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: AppFonts.body, fontSize: 16.5, fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: TextStyle(fontFamily: AppFonts.body, fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatCard extends StatelessWidget {
  const _SeatCard({required this.player, required this.isMe, required this.isHost});
  final RoomPlayer player;
  final bool isMe;
  final bool isHost;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isMe ? AppColors.accent.withValues(alpha: 0.45) : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: isMe ? AppColors.accent : AppColors.surfaceHigh),
                child: Text(player.name.characters.first.toUpperCase(), style: latinStyle(14, weight: FontWeight.w800, color: isMe ? AppColors.ink : AppColors.text)),
              ),
              const Spacer(),
              if (isHost)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: BorderRadius.circular(20)),
                  child: Text(S.t('host'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 9.5, color: AppColors.muted)),
                ),
            ],
          ),
          const Spacer(),
          Text(player.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: latinStyle(13.5, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Row(
            children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: player.ready ? AppColors.good : AppColors.muted)),
              const SizedBox(width: 5),
              Text(player.ready ? S.t('ready') : '…', style: TextStyle(fontFamily: AppFonts.body, fontSize: 10.5, color: AppColors.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptySeat extends StatelessWidget {
  const _EmptySeat();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        color: Colors.white.withValues(alpha: 0.015),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_rounded, color: AppColors.muted, size: 22),
          const SizedBox(height: 6),
          Text(S.t('invite'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 11, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.value, required this.options, required this.onChanged});
  final int value;
  final List<int> options;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
      child: Row(
        children: [
          for (final o in options)
            GestureDetector(
              onTap: onChanged == null ? null : () => onChanged!(o),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: o == value ? AppColors.accent.withValues(alpha: onChanged == null ? 0.5 : 1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text('$o', style: latinStyle(13, weight: FontWeight.w700, color: o == value ? AppColors.ink : AppColors.muted)),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeSegmented extends StatelessWidget {
  const _ModeSegmented({required this.value, required this.onChanged});
  final GameMode value;
  final ValueChanged<GameMode>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
      child: Row(
        children: [
          for (final m in GameMode.values)
            GestureDetector(
              onTap: onChanged == null ? null : () => onChanged!(m),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: m == value ? AppColors.accent.withValues(alpha: onChanged == null ? 0.5 : 1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  m == GameMode.draw ? S.t('drawMode') : S.t('blockMode'),
                  style: TextStyle(
                    fontFamily: AppFonts.body,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: m == value ? AppColors.ink : AppColors.muted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, border: Border.all(color: AppColors.line)),
        child: Icon(icon, size: 18, color: AppColors.text),
      ),
    );
  }
}
