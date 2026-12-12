import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'favorites.dart';
import 'theme/colors.dart';
import 'theme/spacing.dart';
import 'theme/theme.dart';
import 'theme/typography.dart';
import 'widgets/block_button.dart';
import 'widgets/pixel_art.dart';

const control = MethodChannel('quickconnect/control');
const events = EventChannel('quickconnect/state');
const appName = 'Bedrock QuickConnect';
const releaseRepository = String.fromEnvironment(
  'QUICKCONNECT_RELEASE_REPOSITORY',
);

void main() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Pixelify Sans',
    ], await rootBundle.loadString('licenses/PixelifySans-OFL.txt'));
  });
  runApp(const QuickConnect());
}

class QuickConnect extends StatefulWidget {
  const QuickConnect({super.key});
  @override
  State<QuickConnect> createState() => _QuickConnectState();
}

class _QuickConnectState extends State<QuickConnect> {
  final messenger = GlobalKey<ScaffoldMessengerState>();
  final navigator = GlobalKey<NavigatorState>();
  late final StreamSubscription<Object?> subscription;
  late final AppLifecycleListener lifecycle;
  Favorites? favorites;
  String? selected;
  String? loadError;
  Map<Object?, Object?> status = {};
  Future<void> pendingSave = Future.value();
  bool sending = false;
  bool checkingUpdate = false;
  DateTime? lastUpdateCheck;
  int tab = 0;

  bool get active => status['active'] == true;
  Server? get target =>
      favorites?.servers.where((s) => s.id == selected).firstOrNull;

  @override
  void initState() {
    super.initState();
    subscription = events.receiveBroadcastStream().listen((event) {
      if (mounted && event is Map) {
        setState(() => status = Map<Object?, Object?>.of(event));
      }
    }, onError: (Object error) => message(error));
    lifecycle = AppLifecycleListener(onResume: () => unawaited(checkUpdate()));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(checkUpdate());
    });
    unawaited(load());
  }

  Future<void> checkUpdate() async {
    final now = DateTime.now();
    final lastCheck = lastUpdateCheck;
    if (releaseRepository.isEmpty ||
        checkingUpdate ||
        (lastCheck != null &&
            now.difference(lastCheck) < const Duration(minutes: 1))) {
      return;
    }
    checkingUpdate = true;
    lastUpdateCheck = now;
    try {
      final version = await control.invokeMethod<String>('checkUpdate', {
        'repository': releaseRepository,
      });
      final dialogContext = navigator.currentContext;
      if (!mounted || dialogContext == null || version == null) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        lastUpdateCheck = null;
        return;
      }
      final install = await showDialog<bool>(
        context: dialogContext,
        builder: (context) => AlertDialog(
          title: const Text('Neues Update verfügbar'),
          content: Text(
            'Version $version ist verfügbar. Android fragt vor der Installation nach.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Später'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Jetzt aktualisieren'),
            ),
          ],
        ),
      );
      if (mounted && install == true) await installUpdate();
    } on PlatformException {
      // An unavailable release or a network failure should not block the app.
    } finally {
      checkingUpdate = false;
    }
  }

  Future<void> installUpdate() async {
    final progress = showDialog<void>(
      context: navigator.currentContext!,
      barrierDismissible: false,
      builder: (context) => const PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: [
              SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(),
              ),
              SizedBox(width: 16),
              Expanded(child: Text('Update wird vorbereitet …')),
            ],
          ),
        ),
      ),
    );
    Object? failure;
    try {
      await control.invokeMethod<void>('installUpdate');
    } on PlatformException catch (error) {
      failure = error;
    } finally {
      if (mounted) {
        navigator.currentState?.pop();
        if (failure != null) message(failure);
      }
    }
    await progress;
  }

  Future<void> load() async {
    try {
      final stored = await control.invokeMethod<String>('load');
      final snapshot = Favorites.decode(stored);
      final encoded = snapshot.encode();
      if (stored != null && stored != encoded) {
        await control.invokeMethod<void>('save', {'json': encoded});
      }
      if (!mounted) return;
      setState(() {
        favorites = snapshot;
        selected = snapshot.initialSelection;
        loadError = null;
      });
      unawaited(
        control
            .invokeMethod<void>('notifications')
            .catchError((Object e) => message(e)),
      );
    } catch (e) {
      if (mounted)
        setState(
          () => loadError = 'Favoriten konnten nicht geladen werden. $e',
        );
    }
  }

  void message(Object error) {
    if (!mounted) return;
    final text = error is PlatformException
        ? error.message ?? error.code
        : error.toString();
    messenger.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  void update(VoidCallback change) {
    setState(change);
    final payload = favorites!.encode();
    pendingSave = pendingSave.then((_) async {
      try {
        await control.invokeMethod<void>('save', {'json': payload});
      } catch (e) {
        message('Favoriten konnten nicht gespeichert werden. $e');
      }
    });
  }

  @override
  void dispose() {
    lifecycle.dispose();
    unawaited(subscription.cancel());
    super.dispose();
  }

  Future<void> toggle() async {
    final server = target;
    final data = favorites!;
    final wasActive = active;
    setState(() => sending = true);
    try {
      if (wasActive) {
        await control.invokeMethod<void>('stop');
      } else if (server != null) {
        await control.invokeMethod<void>('start', {
          'host': server.host,
          'port': server.port,
          'auto': data.autoStop,
        });
      }
    } catch (e) {
      message(e);
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = favorites?.dark ?? true;
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messenger,
      navigatorKey: navigator,
      theme: buildTheme(dark ? AppColors.dark : AppColors.light),
      themeAnimationDuration: Duration.zero,
      home: Builder(builder: home),
    );
  }

  Widget home(BuildContext context) {
    final data = favorites;
    final c = context.colors;
    final phase = status['phase'];
    final busy = sending || phase == 'STARTING' || phase == 'STOPPING';
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Space.page,
        title: const Row(
          children: [
            GrassBlockIcon(size: 22),
            SizedBox(width: Space.m),
            Text('QuickConnect'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'LAN-Diagnose',
            icon: const Icon(Icons.monitor_heart_outlined),
            onPressed: () => diagnostics(context),
          ),
          IconButton(
            tooltip: 'Einstellungen',
            icon: const Icon(Icons.settings_outlined),
            onPressed: data == null ? null : () => settings(context, data),
          ),
          const SizedBox(width: Space.s),
        ],
      ),
      body: tab == 1
          ? networkLog(context)
          : SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Space.maxWidth),
                  child: data == null
                      ? loadError == null
                            ? Center(child: PixelLoader(color: c.grass))
                            : Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(Space.xl),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        loadError!,
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: Space.m),
                                      OutlinedButton(
                                        onPressed: load,
                                        child: const Text('Erneut versuchen'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                            Space.page,
                            Space.xs,
                            Space.page,
                            Space.xl,
                          ),
                          children: [
                            Text(
                              'Verbinde deine Xbox mit deinen Lieblingsservern.',
                              style: TextStyle(color: c.muted),
                            ),
                            const SizedBox(height: Space.l),
                            connectionCard(context),
                            const SizedBox(height: Space.xxl),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'DEINE SERVER',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(color: c.muted),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Favoriten zuerst, dann nach Name sortieren',
                                  onPressed: data.servers.length < 2
                                      ? null
                                      : () => update(data.sort),
                                  icon: const Icon(Icons.sort),
                                ),
                                const SizedBox(width: Space.xs),
                                IconButton.filled(
                                  tooltip: 'Server hinzufügen',
                                  style: IconButton.styleFrom(
                                    backgroundColor: c.grass,
                                    foregroundColor: c.onGrass,
                                  ),
                                  onPressed: () => edit(context, data),
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            ),
                            const SizedBox(height: Space.s),
                            if (data.servers.isEmpty)
                              emptyServers(context, data),
                            for (final server in data.servers)
                              serverTile(context, data, server),
                          ],
                        ),
                ),
              ),
            ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tab == 0 && data != null)
            SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.fromLTRB(
                Space.page,
                Space.s,
                Space.page,
                Space.m,
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Space.maxWidth),
                  child: BlockButton(
                    danger: active,
                    busy: busy,
                    onPressed: !active && target == null ? null : toggle,
                    icon: active
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    label: active ? 'VERBINDUNG STOPPEN' : 'VERBINDUNG STARTEN',
                  ),
                ),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (value) => setState(() => tab = value),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dns_outlined),
                  selectedIcon: Icon(Icons.dns),
                  label: 'Server',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: 'Netzwerk-Log',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget networkLog(BuildContext context) {
    final c = context.colors;
    final entries =
        (status['log'] as List?)?.whereType<String>().toList() ?? [];
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Space.maxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.page,
              Space.xs,
              Space.page,
              Space.l,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Verbindungsereignisse mit Zeit seit Sitzungsstart. Server- und IP-Adressen fehlen im kopierten Log.',
                  style: TextStyle(color: c.muted),
                ),
                const SizedBox(height: Space.m),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: entries.isEmpty
                        ? null
                        : () async {
                            await Clipboard.setData(
                              ClipboardData(text: entries.join('\n')),
                            );
                            message('Netzwerk-Log kopiert.');
                          },
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Logs kopieren'),
                  ),
                ),
                const SizedBox(height: Space.l),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(Radii.card),
                      border: Border.all(color: c.line),
                    ),
                    child: entries.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PixelDot(color: c.line, size: 12),
                                const SizedBox(height: Space.m),
                                Text(
                                  'Noch keine Verbindungsereignisse.',
                                  style: TextStyle(color: c.muted),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            reverse: true,
                            padding: const EdgeInsets.symmetric(
                              vertical: Space.s,
                            ),
                            itemCount: entries.length,
                            separatorBuilder: (_, _) => const Divider(),
                            itemBuilder: (_, index) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Space.m,
                                vertical: Space.s,
                              ),
                              child: SelectableText(
                                entries[entries.length - index - 1],
                                style: AppType.data.copyWith(
                                  fontSize: 13,
                                  color: c.text,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget connectionCard(BuildContext context) {
    final c = context.colors;
    final phase = status['phase'] as String?;
    const labels = {
      'STARTING': 'LAN-Dienst startet',
      'WAITING': 'Warte auf Bedrock-Verbindung',
      'CONNECTED': 'Bedrock-Client verbunden',
      'TRANSFER': 'Server-Transfer angefordert',
      'RELEASED': 'Lokale Sitzung beendet',
      'STOPPING': 'LAN-Dienst stoppt',
      'ERROR': 'Verbindung fehlgeschlagen',
      'IDLE': 'LAN-Dienst inaktiv',
    };
    final waiting = const {
      'STARTING',
      'WAITING',
      'TRANSFER',
      'STOPPING',
    }.contains(phase);
    final tone = switch (phase) {
      'CONNECTED' => c.grass,
      'ERROR' => c.redstone,
      _ when waiting => c.gold,
      _ when active => c.grass,
      _ => c.muted,
    };
    final server = target;
    final remote = status['target'] as String? ?? '';
    final ip = status['ip'] as String? ?? '';
    final detail = status['detail'] as String? ?? '';

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(color: c.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.card),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const GrassEdge(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.l,
                  Space.s,
                  Space.l,
                  Space.l,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        waiting
                            ? PixelLoader(color: tone, size: 6)
                            : PixelDot(color: tone),
                        const SizedBox(width: Space.s),
                        Flexible(
                          child: Text(
                            phase == null
                                ? 'Bereit zum Verbinden'
                                : labels[phase] ?? 'LAN-Dienst',
                            style: AppType.pixel(
                              15,
                              weight: FontWeight.w600,
                              color: tone == c.muted ? c.text : tone,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.m),
                    Text(
                      server?.name ?? 'Kein Server gewählt',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.2,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      active && remote.isNotEmpty
                          ? remote
                          : server?.address ?? 'Wähle unten einen Server aus.',
                      style: AppType.data.copyWith(color: c.muted),
                    ),
                    if (ip.isNotEmpty || detail.isNotEmpty)
                      const SizedBox(height: Space.s),
                    if (ip.isNotEmpty)
                      Text(
                        'WLAN · $ip',
                        style: AppType.data.copyWith(color: c.muted),
                      ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        style: TextStyle(
                          color: phase == 'ERROR' ? c.redstone : c.muted,
                        ),
                      ),
                    if (active) ...[
                      const SizedBox(height: Space.l),
                      xboxSteps(context),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget xboxSteps(BuildContext context) {
    final c = context.colors;
    const steps = [
      'Minecraft',
      'Spielen',
      'Freunde oder Welten',
      'LAN-Spiele',
      'Bedrock QuickConnect',
    ];
    return Semantics(
      label: 'Xbox: Minecraft → Spielen → Freunde oder Welten → LAN-Spiele → Bedrock QuickConnect',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Space.m),
        decoration: BoxDecoration(
          color: c.raised,
          borderRadius: BorderRadius.circular(Radii.block),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Auf der Xbox',
              style: AppType.pixel(13, color: c.muted, letterSpacing: .8),
            ),
            const SizedBox(height: Space.s),
            Wrap(
              spacing: Space.xs,
              runSpacing: Space.s,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0)
                    Icon(Icons.chevron_right, size: 16, color: c.muted),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.s,
                      vertical: Space.xs,
                    ),
                    decoration: BoxDecoration(
                      color: i == steps.length - 1 ? c.grass : c.surface,
                      borderRadius: BorderRadius.circular(Radii.block),
                      border: Border.all(
                        color: i == steps.length - 1 ? c.grass : c.line,
                      ),
                    ),
                    child: Text(
                      steps[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: i == steps.length - 1 ? c.onGrass : c.text,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget emptyServers(BuildContext context, Favorites data) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.l,
        vertical: Space.xl,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.line, width: 1.5),
      ),
      child: Column(
        children: [
          const GrassBlockIcon(size: 40),
          const SizedBox(height: Space.m),
          Text(
            'Noch keine Server',
            style: AppType.pixel(18, weight: FontWeight.w700, color: c.text),
          ),
          const SizedBox(height: Space.xs),
          Text(
            'Tippe auf +, um einen Server hinzuzufügen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: c.muted),
          ),
          const SizedBox(height: Space.l),
          FilledButton.icon(
            onPressed: () => edit(context, data),
            icon: const Icon(Icons.add),
            label: const Text('Server hinzufügen'),
          ),
        ],
      ),
    );
  }

  Widget serverTile(BuildContext context, Favorites data, Server server) {
    final isSelected = selected == server.id;
    final c = context.colors;
    final isPrimary = data.primary == server.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: Semantics(
        selected: isSelected,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected
                ? Color.alphaBlend(c.grass.withValues(alpha: .08), c.surface)
                : c.surface,
            borderRadius: BorderRadius.circular(Radii.card),
            border: Border.all(
              color: isSelected ? c.grass : c.line,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(Radii.card),
              onTap: () => update(() {
                selected = server.id;
                data.last = server.id;
              }),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  isSelected ? Space.m - 1 : Space.m,
                  isSelected ? Space.m - 1 : Space.m,
                  Space.xs,
                  isSelected ? Space.m - 1 : Space.m,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: c.raised,
                        borderRadius: BorderRadius.circular(Radii.block),
                      ),
                      child: server.icon.isEmpty
                          ? const GrassBlockIcon(size: 26)
                          : Text(
                              server.icon,
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: const TextStyle(fontSize: 22),
                            ),
                    ),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  server.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (isPrimary) ...[
                                const SizedBox(width: Space.s),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: c.grass),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Text(
                                    'STANDARD',
                                    style: AppType.pixel(
                                      10,
                                      color: c.grass,
                                      letterSpacing: .8,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            server.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.data.copyWith(
                              color: c.muted,
                              fontSize: 13,
                            ),
                          ),
                          if (server.description.isNotEmpty)
                            Text(
                              server.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: c.muted, fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.s),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: isSelected ? c.grass : Colors.transparent,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: isSelected ? c.grass : c.line,
                          width: 2,
                        ),
                      ),
                      child: isSelected
                          ? Icon(Icons.check, size: 15, color: c.onGrass)
                          : null,
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Server verwalten',
                      icon: Icon(Icons.more_vert, color: c.muted),
                      onSelected: (action) async {
                        if (action == 'edit') {
                          await edit(context, data, server);
                        }
                        if (action == 'default') {
                          update(() => data.primary = server.id);
                        }
                        if (action == 'delete' && context.mounted) {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialog) => AlertDialog(
                              title: const Text('Server löschen?'),
                              content: Text(server.name),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialog, false),
                                  child: const Text('Abbrechen'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: c.redstone,
                                    foregroundColor: c.onRedstone,
                                  ),
                                  onPressed: () => Navigator.pop(dialog, true),
                                  child: const Text('Löschen'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true && mounted) {
                            update(() {
                              data.remove(server.id);
                              if (selected == server.id) {
                                selected = data.initialSelection;
                              }
                            });
                          }
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Bearbeiten')),
                        PopupMenuItem(
                          value: 'default',
                          child: Text('Als Standard festlegen'),
                        ),
                        PopupMenuItem(value: 'delete', child: Text('Löschen')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> edit(
    BuildContext context,
    Favorites data, [
    Server? previous,
  ]) async {
    final result = await showDialog<Server>(
      context: context,
      builder: (_) => ServerEditor(previous),
    );
    if (result != null && mounted)
      update(() {
        data.put(result);
        selected = result.id;
        data.last = result.id;
      });
  }

  void settings(BuildContext context, Favorites data) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, refresh) {
          void change(VoidCallback action) {
            update(action);
            refresh(() {});
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: Space.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.page,
                    0,
                    Space.page,
                    Space.s,
                  ),
                  child: Text(
                    'Einstellungen',
                    style: Theme.of(sheet).textTheme.titleLarge,
                  ),
                ),
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  value: data.dark,
                  onChanged: (value) => change(() => data.dark = value),
                ),
                SwitchListTile(
                  title: const Text('Letzten Server beim Start auswählen'),
                  value: data.remember,
                  onChanged: (value) => change(() => data.remember = value),
                ),
                SwitchListTile(
                  title: const Text('Nach lokaler Übergabe stoppen'),
                  subtitle: const Text(
                    'Beendet den LAN-Dienst nach der lokalen Übergabe.',
                  ),
                  value: data.autoStop,
                  onChanged: (value) => change(() => data.autoStop = value),
                ),
                const Divider(),
                ListTile(
                  title: const Text('LAN-Netzwerkdiagnose'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => diagnostics(sheet),
                ),
                ListTile(
                  title: const Text('Open-Source-Lizenzen'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final text = await rootBundle.loadString('THIRD-PARTY.md');
                    if (!sheet.mounted) return;
                    await showDialog<void>(
                      context: sheet,
                      builder: (dialog) => AlertDialog(
                        title: const Text('Open-Source-Lizenzen'),
                        content: SingleChildScrollView(child: Text(text)),
                        actions: [
                          TextButton(
                            onPressed: () => showLicensePage(
                              context: dialog,
                              applicationName: appName,
                              applicationVersion: '0.1.3',
                            ),
                            child: const Text('Flutter-Lizenzen'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const ListTile(
                  title: Text('Version 0.1.3'),
                  subtitle: Text('NetherNet · Bedrock-Protokoll 2225'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> diagnostics(BuildContext context) async {
    String network;
    try {
      network =
          await control.invokeMethod<String>('wifi') ?? 'Kein WLAN mit IPv4';
    } catch (_) {
      network = 'WLAN-Status konnte nicht gelesen werden';
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('LAN-Diagnose'),
        content: SingleChildScrollView(
          child: Text(
            [
              'WLAN: $network',
              'Discovery: UDP 7551',
              'WebRTC: IPv4/UDP im WLAN',
              if (status['detail'] case final String text when text.isNotEmpty)
                text,
              'Handy und Xbox müssen im selben lokalen Netz sein. Ein Gastnetz oder die Client-Isolation kann Discovery und WebRTC blockieren.',
            ].join('\n\n'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Schließen'),
          ),
        ],
      ),
    );
  }
}

class ServerEditor extends StatefulWidget {
  const ServerEditor(this.previous, {super.key});
  final Server? previous;
  @override
  State<ServerEditor> createState() => _ServerEditorState();
}

class _ServerEditorState extends State<ServerEditor> {
  late final name = TextEditingController(text: widget.previous?.name);
  late final host = TextEditingController(text: widget.previous?.host);
  late final port = TextEditingController(
    text: widget.previous?.port.toString() ?? '19132',
  );
  late final icon = TextEditingController(text: widget.previous?.icon);
  late final description = TextEditingController(
    text: widget.previous?.description,
  );
  late bool favorite = widget.previous?.favorite ?? true;
  String? error;

  @override
  void dispose() {
    for (final controller in [name, host, port, icon, description]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.previous == null ? 'Server hinzufügen' : 'Server bearbeiten',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
            autofocus: true,
          ),
          const SizedBox(height: Space.m),
          TextField(
            controller: host,
            decoration: const InputDecoration(labelText: 'Domain oder IPv4'),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: Space.m),
          TextField(
            controller: port,
            decoration: const InputDecoration(labelText: 'Port'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: Space.m),
          TextField(
            controller: icon,
            decoration: const InputDecoration(labelText: 'Symbol (optional)'),
          ),
          const SizedBox(height: Space.m),
          TextField(
            controller: description,
            decoration: const InputDecoration(
              labelText: 'Beschreibung (optional)',
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Favorit'),
            value: favorite,
            onChanged: (value) => setState(() => favorite = value),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(
                error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Abbrechen'),
      ),
      FilledButton(
        onPressed: () {
          try {
            final server = Server.validated(
              widget.previous?.id ??
                  DateTime.now().microsecondsSinceEpoch.toString(),
              name.text,
              host.text,
              port.text,
              icon.text,
              description.text,
              favorite,
            );
            Navigator.pop(context, server);
          } on FormatException catch (e) {
            setState(() => error = e.message);
          }
        },
        child: const Text('Speichern'),
      ),
    ],
  );
}
