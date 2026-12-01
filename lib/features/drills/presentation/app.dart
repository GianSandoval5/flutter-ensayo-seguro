import 'package:material_ui/material_ui.dart';

import '../domain/drill.dart';
import 'drill_store.dart';

const navy = Color(0xFF16324F);
const sky = Color(0xFF5B8DEF);
const sand = Color(0xFFF7F3EA);
const coral = Color(0xFFE66F51);
const safe = Color(0xFF2D8A69);

class EnsayoSeguroApp extends StatefulWidget {
  const EnsayoSeguroApp({super.key, required this.store});
  final DrillStore store;
  @override
  State<EnsayoSeguroApp> createState() => _EnsayoSeguroAppState();
}

class _EnsayoSeguroAppState extends State<EnsayoSeguroApp> {
  @override
  void initState() {
    super.initState();
    widget.store.refresh();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Ensayo Seguro',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: sky,
        primary: navy,
        secondary: coral,
        surface: sand,
      ),
      scaffoldBackgroundColor: sand,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      cardTheme: const CardThemeData(color: Colors.white, elevation: 0),
    ),
    home: DashboardPage(store: widget.store),
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key, required this.store});
  final DrillStore store;
  Future<void> _create(BuildContext context) async {
    final value = await Navigator.push<FamilyDrill>(
      context,
      MaterialPageRoute(builder: (_) => const DrillFormPage()),
    );
    if (value != null) {
      await store.save(value);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Ensayo Seguro'),
      actions: [
        IconButton(
          tooltip: 'Ver aprendizajes',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => InsightsPage(store: store)),
          ),
          icon: const Icon(Icons.insights_outlined),
        ),
        IconButton(
          tooltip: 'Actualizar',
          onPressed: store.busy ? null : store.refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _create(context),
      icon: const Icon(Icons.add),
      label: const Text('Planear simulacro'),
    ),
    body: AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        if (store.busy && store.drills.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (store.error != null && store.drills.isEmpty) {
          return _Message(
            icon: Icons.cloud_off,
            title: 'No pudimos abrir la bitácora',
            body: store.error!,
            action: FilledButton(
              onPressed: store.refresh,
              child: const Text('Reintentar'),
            ),
          );
        }
        final planned = store.planned();
        if (planned.isEmpty) {
          return _Message(
            icon: Icons.home_work_outlined,
            title: 'Practicar también es prepararse',
            body: 'Planifica un ejercicio familiar, asigna roles y registra qué mejorar.',
            action: FilledButton(
              onPressed: () => _create(context),
              child: const Text('Crear primer simulacro'),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: store.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
            children: [
              const Text(
                'Próximos ensayos',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Un espacio privado para practicar. En una emergencia real, sigue siempre a las autoridades.',
              ),
              if (store.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: MaterialBanner(
                    content: Text(store.error!),
                    actions: [
                      TextButton(
                        onPressed: store.refresh,
                        child: const Text('REINTENTAR'),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              ...planned.map(
                (drill) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: sky.withValues(alpha: .16),
                        child: const Icon(Icons.route_outlined, color: navy),
                      ),
                      title: Text(
                        drill.title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        '${drill.hazard} · ${_date(drill.scheduledFor)}\n${drill.meetingPoint}',
                      ),
                      isThreeLine: true,
                      trailing: Chip(
                        label: Text('${drill.roles.length} roles'),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DrillDetailPage(store: store, drillId: drill.id),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class DrillFormPage extends StatefulWidget {
  const DrillFormPage({super.key, this.initial});
  final FamilyDrill? initial;
  @override
  State<DrillFormPage> createState() => _DrillFormPageState();
}

class _DrillFormPageState extends State<DrillFormPage> {
  final key = GlobalKey<FormState>();
  late final TextEditingController title, hazard, point, route, date;
  @override
  void initState() {
    super.initState();
    final value = widget.initial;
    title = TextEditingController(text: value?.title ?? '');
    hazard = TextEditingController(text: value?.hazard ?? '');
    point = TextEditingController(text: value?.meetingPoint ?? '');
    route = TextEditingController(text: value?.route ?? '');
    date = TextEditingController(
      text:
          value?.scheduledFor.toIso8601String().split('T').first ??
          DateTime.now()
              .add(const Duration(days: 7))
              .toIso8601String()
              .split('T')
              .first,
    );
  }

  @override
  void dispose() {
    title.dispose();
    hazard.dispose();
    point.dispose();
    route.dispose();
    date.dispose();
    super.dispose();
  }

  void save() {
    if (!key.currentState!.validate()) {
      return;
    }
    final initial = widget.initial;
    Navigator.pop(
      context,
      FamilyDrill(
        id: initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.text.trim(),
        hazard: hazard.text.trim(),
        meetingPoint: point.text.trim(),
        route: route.text.trim(),
        scheduledFor: DateTime.parse(date.text),
        status: initial?.status ?? DrillStatus.planned,
        roles: initial?.roles ?? const [],
        result: initial?.result,
      ).validated(),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.initial == null ? 'Nuevo simulacro' : 'Editar simulacro',
      ),
    ),
    body: _Form(
      keyValue: key,
      children: [
        const Text(
          'Define un ejercicio claro',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: navy,
          ),
        ),
        TextFormField(
          controller: title,
          maxLength: 80,
          decoration: const InputDecoration(
            labelText: 'Nombre del ejercicio',
            hintText: 'Ej. salida ordenada de casa',
          ),
          validator: _required,
        ),
        TextFormField(
          controller: hazard,
          decoration: const InputDecoration(
            labelText: 'Peligro que se practicará',
            hintText: 'Ej. sismo',
          ),
          validator: _required,
        ),
        TextFormField(
          controller: point,
          decoration: const InputDecoration(labelText: 'Punto de reunión'),
          validator: _required,
        ),
        TextFormField(
          controller: route,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Ruta acordada'),
          validator: _required,
        ),
        TextFormField(
          controller: date,
          decoration: const InputDecoration(
            labelText: 'Fecha',
            hintText: 'AAAA-MM-DD',
          ),
          keyboardType: TextInputType.datetime,
          validator: _dateValidator,
        ),
        FilledButton(onPressed: save, child: const Text('Guardar simulacro')),
      ],
    ),
  );
}

class DrillDetailPage extends StatelessWidget {
  const DrillDetailPage({
    super.key,
    required this.store,
    required this.drillId,
  });
  final DrillStore store;
  final String drillId;
  Future<void> _edit(BuildContext context, FamilyDrill drill) async {
    final value = await Navigator.push<FamilyDrill>(
      context,
      MaterialPageRoute(builder: (_) => DrillFormPage(initial: drill)),
    );
    if (value != null) {
      await store.save(value);
    }
  }

  Future<void> _role(BuildContext context, FamilyDrill drill) async {
    final value = await Navigator.push<DrillRole>(
      context,
      MaterialPageRoute(builder: (_) => const RoleFormPage()),
    );
    if (value != null) {
      await store.save(drill.upsertRole(value));
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: store,
    builder: (context, _) {
      final drill = store.byId(drillId);
      if (drill == null) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Simulacro no disponible')),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: Text(drill.title),
          actions: [
            IconButton(
              tooltip: 'Editar',
              onPressed: () => _edit(context, drill),
              icon: const Icon(Icons.edit_outlined),
            ),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'delete' && await _confirm(context)) {
                  final ok = await store.remove(drill.id);
                  if (ok && context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Eliminar simulacro'),
                ),
              ],
            ),
          ],
        ),
        floatingActionButton: drill.status == DrillStatus.planned
            ? FloatingActionButton.extended(
                onPressed: () => _role(context, drill),
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Asignar rol'),
              )
            : null,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
          children: [
            Text(
              drill.hazard,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
            Text('Programado para ${_date(drill.scheduledFor)}'),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Punto de reunión',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      drill.meetingPoint,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Divider(),
                    const Text(
                      'Ruta acordada',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(drill.route),
                  ],
                ),
              ),
            ),
            if (drill.status == DrillStatus.planned) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        RunDrillPage(store: store, drillId: drill.id),
                  ),
                ),
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Ejecutar y evaluar'),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'Roles familiares',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (drill.roles.isEmpty)
              const _InlineEmpty(
                text: 'Aún no hay roles. Asigna una tarea concreta a cada participante.',
              )
            else
              ...drill.roles.map(
                (role) => Card(
                  child: CheckboxListTile(
                    value: role.done,
                    onChanged:
                        drill.status == DrillStatus.completed || store.busy
                        ? null
                        : (_) => store.save(drill.toggleRole(role.id)),
                    title: Text(role.person),
                    subtitle: Text(role.task),
                    secondary: Icon(
                      role.done
                          ? Icons.check_circle
                          : Icons.assignment_ind_outlined,
                      color: role.done ? safe : coral,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 22),
            const Text(
              'Retrospectiva',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (drill.result == null)
              const _InlineEmpty(
                text: 'Al terminar, registra el tiempo y una acción concreta de mejora.',
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _duration(drill.result!.durationSeconds),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: safe,
                        ),
                      ),
                      Text('Realizado ${_dateTime(drill.result!.completedAt)}'),
                      const SizedBox(height: 12),
                      const Text(
                        'Funcionó',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        drill.result!.worked.isEmpty
                            ? 'Sin nota'
                            : drill.result!.worked,
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Próxima mejora',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(drill.result!.improve),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class RoleFormPage extends StatefulWidget {
  const RoleFormPage({super.key});
  @override
  State<RoleFormPage> createState() => _RoleFormPageState();
}

class _RoleFormPageState extends State<RoleFormPage> {
  final key = GlobalKey<FormState>();
  final person = TextEditingController();
  final task = TextEditingController();
  @override
  void dispose() {
    person.dispose();
    task.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Asignar rol')),
    body: _Form(
      keyValue: key,
      children: [
        const Text(
          'Una persona, una tarea',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: navy,
          ),
        ),
        TextFormField(
          controller: person,
          maxLength: 60,
          decoration: const InputDecoration(labelText: 'Participante'),
          validator: _required,
        ),
        TextFormField(
          controller: task,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'Responsabilidad',
            hintText: 'Ej. llevar la mochila',
          ),
          validator: _required,
        ),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) {
              Navigator.pop(
                context,
                DrillRole(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  person: person.text.trim(),
                  task: task.text.trim(),
                ),
              );
            }
          },
          child: const Text('Guardar rol'),
        ),
      ],
    ),
  );
}

class RunDrillPage extends StatefulWidget {
  const RunDrillPage({super.key, required this.store, required this.drillId});
  final DrillStore store;
  final String drillId;
  @override
  State<RunDrillPage> createState() => _RunDrillPageState();
}

class _RunDrillPageState extends State<RunDrillPage> {
  final key = GlobalKey<FormState>();
  final minutes = TextEditingController();
  final seconds = TextEditingController();
  final worked = TextEditingController();
  final improve = TextEditingController();
  @override
  void dispose() {
    minutes.dispose();
    seconds.dispose();
    worked.dispose();
    improve.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      final drill = widget.store.byId(widget.drillId)!;
      return Scaffold(
        appBar: AppBar(title: const Text('Evaluar ejercicio')),
        body: _Form(
          keyValue: key,
          children: [
            Text(
              drill.title,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
            const Text(
              'Registra el tiempo observado al finalizar. Esta app no envía alertas ni reemplaza protocolos oficiales.',
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: minutes,
                    decoration: const InputDecoration(labelText: 'Minutos'),
                    keyboardType: TextInputType.number,
                    validator: _number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: seconds,
                    decoration: const InputDecoration(labelText: 'Segundos'),
                    keyboardType: TextInputType.number,
                    validator: _number,
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: worked,
              maxLength: 240,
              maxLines: 3,
              decoration: const InputDecoration(labelText: '¿Qué funcionó?'),
            ),
            TextFormField(
              controller: improve,
              maxLength: 240,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '¿Qué mejorarán?',
                hintText: 'Una acción concreta',
              ),
              validator: _required,
            ),
            FilledButton.icon(
              onPressed: widget.store.busy
                  ? null
                  : () async {
                      if (!key.currentState!.validate()) {
                        return;
                      }
                      final total =
                          int.parse(minutes.text) * 60 +
                          int.parse(seconds.text);
                      if (total < 1) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('El tiempo debe ser mayor que cero.'),
                          ),
                        );
                        return;
                      }
                      final ok = await widget.store.save(
                        drill.complete(
                          DrillResult(
                            completedAt: DateTime.now(),
                            durationSeconds: total,
                            worked: worked.text.trim(),
                            improve: improve.text.trim(),
                          ),
                        ),
                      );
                      if (ok && context.mounted) {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      }
                    },
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Cerrar simulacro'),
            ),
          ],
        ),
      );
    },
  );
}

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key, required this.store});
  final DrillStore store;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Aprendizajes')),
    body: AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final done = store.completed();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Mejorar con cada práctica',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.w900,
                color: navy,
              ),
            ),
            const Text(
              'Resumen local de ejercicios realizados. No evalúa ni certifica seguridad.',
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Realizados',
                    value: '${done.length}',
                    color: safe,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Metric(
                    label: 'Tiempo medio',
                    value: _duration(store.averageSeconds()),
                    color: sky,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Acciones de mejora',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (done.isEmpty)
              const _InlineEmpty(
                text: 'Cierra un simulacro para empezar a registrar aprendizajes.',
              )
            else
              ...done.map(
                (drill) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.lightbulb_outline, color: coral),
                    title: Text(drill.title),
                    subtitle: Text(drill.result!.improve),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });
  final String label, value;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class _Form extends StatelessWidget {
  const _Form({required this.keyValue, required this.children});
  final GlobalKey<FormState> keyValue;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Form(
    key: keyValue,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: children
          .expand((item) => [item, const SizedBox(height: 16)])
          .toList(),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
  });
  final IconData icon;
  final String title, body;
  final Widget action;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(icon, size: 56, color: sky),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(body, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          action,
        ],
      ),
    ),
  );
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const Icon(Icons.inbox_outlined),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    ),
  );
}

String? _required(String? value) =>
    value == null || value.trim().isEmpty ? 'Este campo es obligatorio' : null;
String? _dateValidator(String? value) =>
    value == null || DateTime.tryParse(value) == null
    ? 'Usa una fecha válida'
    : null;
String? _number(String? value) {
  final parsed = int.tryParse(value ?? '');
  return parsed == null || parsed < 0 || parsed > 999 ? 'Usa 0 a 999' : null;
}

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
String _dateTime(DateTime value) {
  final local = value.toLocal();
  return '${_date(local)} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
}

String _duration(int seconds) =>
    seconds == 0 ? '—' : '${seconds ~/ 60}m ${seconds % 60}s';
Future<bool> _confirm(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('¿Eliminar simulacro?'),
        content: const Text('También se eliminarán sus roles y retrospectiva.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    ) ??
    false;
