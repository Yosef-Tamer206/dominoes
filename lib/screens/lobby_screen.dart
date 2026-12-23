import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../i18n.dart';
import '../theme.dart';
import '../ui/common.dart';
import 'board_screen.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  int players = 4;
  bool teams = true;
  final String code = '4KQ7';

  static const List<Map<String, dynamic>> seats = [
    {'name': 'Yousef', 'me': true, 'host': true, 'ready': true},
    {'name': 'Ahmed', 'me': false, 'host': false, 'ready': true},
    {'name': 'Osama', 'me': false, 'host': false, 'ready': false},
    {'name': 'Hamza', 'me': false, 'host': false, 'ready': true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _RoundIcon(icon: Icons.arrow_back_rounded, onTap: () => Navigator.of(context).maybePop()),
                    const SizedBox(width: 12),
                    Text(S.t('room'), style: TextStyle(fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
                    const Spacer(),
                    const LangPill(),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(colors: [Color(0xFF1E252F), Color(0xFF141A22)]),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(S.t('roomCode'), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: AppColors.muted)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.good.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.good, shape: BoxShape.circle)),
                                const SizedBox(width: 6),
                                Text(S.t('waiting'), style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: AppColors.good)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(code, style: latinStyle(40, weight: FontWeight.w800, spacing: 10)),
                          const SizedBox(width: 14),
                          GestureDetector(
                            onTap: () => Clipboard.setData(ClipboardData(text: code)),
                            child: Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceHigh,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: const Icon(Icons.copy_rounded, size: 16, color: AppColors.text),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(S.t('share'), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.42,
                  children: [
                    for (var i = 0; i < players; i++) _SeatCard(seat: seats[i]),
                    for (var i = players; i < 4; i++) const _EmptySeat(),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(S.t('players'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.muted)),
                    const Spacer(),
                    _Segmented(
                      value: players,
                      options: const [2, 3, 4],
                      onChanged: (v) => setState(() => players = v),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.t('teams'), style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: AppColors.text)),
                        const SizedBox(height: 2),
                        Text(S.t('teamsSub'), style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.muted)),
                      ],
                    ),
                    const Spacer(),
                    Switch(
                      value: teams,
                      activeThumbColor: AppColors.ink,
                      activeTrackColor: AppColors.accent,
                      onChanged: (v) => setState(() => teams = v),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BoardScreen.offlineDemo(players: players, teams: teams)),
                    ),
                    child: Text(S.t('start'), style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SeatCard extends StatelessWidget {
  const _SeatCard({required this.seat});
  final Map<String, dynamic> seat;

  @override
  Widget build(BuildContext context) {
    final name = seat['name'] as String;
    final initial = name.substring(0, 1);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (seat['me'] as bool) ? AppColors.accent.withValues(alpha: 0.45) : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (seat['me'] as bool) ? AppColors.accent : AppColors.surfaceHigh,
                ),
                child: Text(initial, style: latinStyle(15, weight: FontWeight.w800, color: (seat['me'] as bool) ? AppColors.ink : AppColors.text)),
              ),
              const Spacer(),
              if (seat['host'] as bool)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: BorderRadius.circular(20)),
                  child: Text(S.t('host'), style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5, color: AppColors.muted)),
                ),
            ],
          ),
          const Spacer(),
          Text(name, style: latinStyle(14, weight: FontWeight.w700)),
          const SizedBox(height: 3),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (seat['ready'] as bool) ? AppColors.good : AppColors.muted,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                (seat['ready'] as bool) ? S.t('ready') : '…',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: AppColors.muted),
              ),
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
        border: Border.all(color: AppColors.line, style: BorderStyle.solid),
        color: Colors.white.withValues(alpha: 0.015),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_rounded, color: AppColors.muted, size: 22),
          const SizedBox(height: 6),
          Text(S.t('invite'), style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.value, required this.options, required this.onChanged});
  final int value;
  final List<int> options;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.line)),
      child: Row(
        children: [
          for (final o in options)
            GestureDetector(
              onTap: () => onChanged(o),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: o == value ? AppColors.accent : Colors.transparent,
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
