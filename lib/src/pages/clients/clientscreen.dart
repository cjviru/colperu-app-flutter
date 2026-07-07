import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../../controllers/session_controller.dart';
import 'clientscontroller.dart';

class ClientScreen extends StatelessWidget {
  ClientScreen({super.key});

  final ClientsController c = Get.put(ClientsController());

  static final _workerColors = [
    ColorsApp.blueBg, ColorsApp.greenBg, ColorsApp.orangeBg,
    ColorsApp.purpleBg, ColorsApp.redBg,
  ];
  static final _workerTextColors = [
    ColorsApp.blueNavy, ColorsApp.greenDark, ColorsApp.orangeDark,
    ColorsApp.purpleText, ColorsApp.redDark,
  ];

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(r),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorsApp.blueNavy,
        onPressed: () => Get.toNamed('/clientes/crear')?.then((_) => c.loadClients()),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _filterCard(context, r),
          _estadoFilterChips(r),
          _resultsLabel(r),
          Expanded(child: _clientList(r)),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(Responsive r) {
    final isAdmin = Get.find<SessionController>().isAdmin;
    return AppBar(
      backgroundColor: ColorsApp.blueNavy, elevation: 0,
      toolbarHeight: r.hp(7),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: Text('Clientes', style: TextStyle(
        color: Colors.white, fontSize: r.ip(2), fontWeight: FontWeight.w700)),
      actions: [
        Obx(() => Container(
          margin: EdgeInsets.only(right: isAdmin ? r.wp(2) : r.wp(1.5)),
          padding: EdgeInsets.symmetric(horizontal: r.wp(2.5), vertical: r.hp(0.4)),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(r.ip(1)),
          ),
          child: Text('${c.filtered.length} total',
              style: TextStyle(color: Colors.white, fontSize: r.ip(1.3))),
        )),
        if (!isAdmin)
          GestureDetector(
            onTap: () => Get.toNamed('/perfil'),
            child: Container(
              margin: EdgeInsets.only(right: r.wp(3)),
              width: r.ip(3.8),
              height: r.ip(3.8),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
              child: Icon(Icons.person, size: r.ip(1.9), color: Colors.white),
            ),
          ),
      ],
    );
  }

  // ── Tarjeta de filtros ─────────────────────────────────────────────────────
  Widget _filterCard(BuildContext context, Responsive r) {
    return Container(
      margin: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.8), r.wp(4), 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Obx(() => c.workerLocked.value
            ? _lockedWorkerBadge(r)
            : _workerDropdownButton(context, r)),
        Divider(height: 1, thickness: 0.5, indent: r.wp(4), endIndent: r.wp(4)),
        _searchField(r),
      ]),
    );
  }

  // Badge fijo para cobrador (sin dropdown)
  Widget _lockedWorkerBadge(Responsive r) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.8)),
      child: Row(children: [
        Container(
          width: r.ip(3.2), height: r.ip(3.2),
          decoration: BoxDecoration(
            color: ColorsApp.blueBg, borderRadius: BorderRadius.circular(r.ip(0.7))),
          child: Icon(Icons.person_outline, size: r.ip(1.8), color: ColorsApp.blueNavy),
        ),
        SizedBox(width: r.wp(3)),
        Expanded(child: Text(c.selectedWorker.value, style: TextStyle(
          fontSize: r.ip(1.5), fontWeight: FontWeight.w600, color: ColorsApp.textDark))),
        Container(
          padding: EdgeInsets.symmetric(horizontal: r.wp(2), vertical: r.hp(0.3)),
          decoration: BoxDecoration(
            color: ColorsApp.blueBg, borderRadius: BorderRadius.circular(r.ip(0.5))),
          child: Text('Mis clientes', style: TextStyle(
            fontSize: r.ip(1.2), color: ColorsApp.blueNavy)),
        ),
      ]),
    );
  }

  // ── Botón desplegable de cobrador (solo admin) ─────────────────────────────
  Widget _workerDropdownButton(BuildContext context, Responsive r) {
    return Obx(() {
      final current    = c.selectedWorker.value;
      final isFiltered = current != 'Todos';
      return InkWell(
        borderRadius: BorderRadius.vertical(top: Radius.circular(r.ip(1.4))),
        onTap: () => _showWorkerSheet(context, r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.8)),
          child: Row(children: [
            Container(
              width: r.ip(3.2), height: r.ip(3.2),
              decoration: BoxDecoration(
                color: isFiltered ? ColorsApp.blueBg : ColorsApp.bgPage,
                borderRadius: BorderRadius.circular(r.ip(0.7)),
              ),
              child: Icon(Icons.people_outline, size: r.ip(1.8),
                  color: isFiltered ? ColorsApp.blueNavy : ColorsApp.textMuted),
            ),
            SizedBox(width: r.wp(3)),
            Expanded(
              child: Text(
                isFiltered ? current : 'Todos los cobradores',
                style: TextStyle(
                  fontSize: r.ip(1.5),
                  color: isFiltered ? ColorsApp.textDark : ColorsApp.textMuted,
                  fontWeight: isFiltered ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (isFiltered)
              GestureDetector(
                onTap: () => c.setWorker('Todos'),
                child: Container(
                  padding: EdgeInsets.all(r.wp(0.8)),
                  decoration: BoxDecoration(color: ColorsApp.bgPage, shape: BoxShape.circle),
                  child: Icon(Icons.close, size: r.ip(1.5), color: ColorsApp.textMuted),
                ),
              )
            else
              Icon(Icons.keyboard_arrow_down, color: ColorsApp.textMuted, size: r.ip(2.2)),
          ]),
        ),
      );
    });
  }

  Widget _searchField(Responsive r) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(0.6)),
      child: TextField(
        onChanged: c.setSearch,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          hintText: 'Buscar por nombre, DNI o teléfono…',
          hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          prefixIcon: Icon(Icons.search, color: ColorsApp.textMuted, size: r.ip(2)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: r.hp(1.6)),
        ),
      ),
    );
  }

  void _showWorkerSheet(BuildContext context, Responsive r) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => _WorkerPickerSheet(controller: c),
    );
  }

  Widget _resultsLabel(Responsive r) {
    return Obx(() {
      final count  = c.filtered.length;
      final worker = c.selectedWorker.value;
      final label  = worker == 'Todos'
          ? '$count clientes encontrados'
          : '$count clientes de $worker';
      return Padding(
        padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.4), r.wp(4), r.hp(0.8)),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(label, style: TextStyle(
            fontSize: r.ip(1.3), color: ColorsApp.textMuted, fontWeight: FontWeight.w500)),
        ),
      );
    });
  }

  // ── Chips de estado ───────────────────────────────────────────────────────
  Widget _estadoFilterChips(Responsive r) {
    const filters = [
      ('todos',    'Todos',    Color(0xFF1E3A5F)),
      ('al_dia',   'Al día',   Color(0xFF16A34A)),
      ('solvente', 'Solvente', Color(0xFF1E40AF)),
      ('moroso',   'Moroso',   Color(0xFFEA580C)),
      ('expirado', 'Expirado', Color(0xFFDC2626)),
    ];
    return Obx(() => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.2), r.wp(4), 0),
      child: Row(
        children: filters.map((f) {
          final selected = c.filterEstado.value == f.$1;
          return Padding(
            padding: EdgeInsets.only(right: r.wp(2)),
            child: GestureDetector(
              onTap: () => c.setEstadoFilter(f.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(
                    horizontal: r.wp(3.5), vertical: r.hp(0.7)),
                decoration: BoxDecoration(
                  color: selected ? f.$3 : Colors.white,
                  borderRadius: BorderRadius.circular(r.ip(2)),
                  border: Border.all(
                      color: selected
                          ? f.$3
                          : Colors.black.withValues(alpha: 0.12)),
                ),
                child: Text(f.$2,
                    style: TextStyle(
                      fontSize: r.ip(1.3),
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : ColorsApp.textMuted,
                    )),
              ),
            ),
          );
        }).toList(),
      ),
    ));
  }

  // ── Lista de clientes ──────────────────────────────────────────────────────
  Widget _clientList(Responsive r) {
    return Obx(() {
      if (c.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (c.errorMsg.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(r.wp(6)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.cloud_off_outlined, size: r.ip(5), color: ColorsApp.greyInactive),
              SizedBox(height: r.hp(1.5)),
              Text(c.errorMsg.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textMuted)),
              SizedBox(height: r.hp(2)),
              ElevatedButton.icon(
                onPressed: c.loadClients,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(backgroundColor: ColorsApp.blueNavy),
              ),
            ]),
          ),
        );
      }
      final list = c.filtered;
      if (list.isEmpty) return _emptyState(r);
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(r.wp(4), 0, r.wp(4), r.hp(10)),
        itemCount: list.length,
        separatorBuilder: (_, __) => SizedBox(height: r.hp(2)),
        itemBuilder: (_, i) => _clientCard(r, list[i]),
      );
    });
  }

  Widget _clientCard(Responsive r, Cliente client) {
    Color gradStart, gradEnd;
    switch (client.estado) {
      case 'expirado':
        gradStart = const Color(0xFFDC2626);
        gradEnd   = const Color(0xFFB91C1C);
        break;
      case 'moroso':
        gradStart = const Color(0xFFEA580C);
        gradEnd   = const Color(0xFFC2410C);
        break;
      case 'solvente':
        gradStart = ColorsApp.blueNavy;
        gradEnd   = const Color(0xFF1E40AF);
        break;
      case 'al_dia':
        gradStart = const Color(0xFF16A34A);
        gradEnd   = const Color(0xFF15803D);
        break;
      default:
        gradStart = const Color(0xFF64748B);
        gradEnd   = const Color(0xFF475569);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: r.ip(1.6),
            offset: Offset(0, r.hp(0.5)),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Cabecera ───────────────────────────────────────────────────
          GestureDetector(
            onTap: () async {
              await Get.toNamed('/clientes/detalle', arguments: client);
              c.loadClients();
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: r.wp(4), vertical: r.hp(1)),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [gradStart, gradEnd],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(
                    client.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: r.ip(1.7),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: r.wp(2)),
                if (client.estado.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: r.wp(2.5), vertical: r.hp(0.4)),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(r.ip(2)),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.5), width: 1),
                    ),
                    child: Text(
                      client.estadoLabel,
                      style: TextStyle(
                        fontSize: r.ip(1.1),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          // ── Cuerpo ─────────────────────────────────────────────────────
          GestureDetector(
            onTap: () async {
              await Get.toNamed('/clientes/detalle', arguments: client);
              c.loadClients();
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  r.wp(4), r.hp(1.4), r.wp(4), r.hp(1.2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.person_outline,
                        size: r.ip(1.6), color: ColorsApp.textMuted),
                    SizedBox(width: r.wp(1.5)),
                    Expanded(
                      child: Text(client.cobrador,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: r.ip(1.4),
                              color: ColorsApp.textDark)),
                    ),
                  ]),
                  SizedBox(height: r.hp(0.6)),
                  Row(children: [
                    Icon(Icons.badge_outlined,
                        size: r.ip(1.6), color: ColorsApp.textMuted),
                    SizedBox(width: r.wp(1.5)),
                    Text(client.dni,
                        style: TextStyle(
                            fontSize: r.ip(1.4),
                            color: ColorsApp.textMuted)),
                    if (client.totalPrestado.isNotEmpty) ...[
                      const Spacer(),
                      Icon(Icons.monetization_on_outlined,
                          size: r.ip(1.6), color: ColorsApp.textMuted),
                      SizedBox(width: r.wp(1.5)),
                      Text(client.totalPrestado,
                          style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w700,
                              color: ColorsApp.textDark)),
                    ],
                  ]),
                  if (client.prestamosCount > 0) ...[
                    SizedBox(height: r.hp(0.6)),
                    Row(children: [
                      Icon(Icons.receipt_long_outlined,
                          size: r.ip(1.6), color: ColorsApp.textMuted),
                      SizedBox(width: r.wp(1.5)),
                      Text(
                        '${client.prestamosCount} préstamo${client.prestamosCount > 1 ? 's' : ''}',
                        style: TextStyle(
                            fontSize: r.ip(1.3),
                            color: ColorsApp.textMuted),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ),
          // ── Fila de acciones ────────────────────────────────────────────
          const Divider(height: 0, thickness: 0.5),
          IntrinsicHeight(
            child: Row(children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    await Get.toNamed('/clientes/detalle', arguments: client);
                    c.loadClients();
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.visibility_outlined,
                            size: r.ip(1.8), color: ColorsApp.textMuted),
                        SizedBox(width: r.wp(1.5)),
                        Text('Ver detalle',
                            style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w600,
                              color: ColorsApp.textMuted,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 0, thickness: 0.5),
              Expanded(
                child: InkWell(
                  onTap: () =>
                      Get.toNamed('/clientes/editar', arguments: client),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_outlined,
                            size: r.ip(1.8), color: ColorsApp.blueNavy),
                        SizedBox(width: r.wp(1.5)),
                        Text('Editar',
                            style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w600,
                              color: ColorsApp.blueNavy,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
              const VerticalDivider(width: 0, thickness: 0.5),
              Expanded(
                child: InkWell(
                  onTap: () => _confirmDelete(client),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline,
                            size: r.ip(1.8), color: ColorsApp.redDark),
                        SizedBox(width: r.wp(1.5)),
                        Text('Eliminar',
                            style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w600,
                              color: ColorsApp.redDark,
                            )),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Cliente client) {
    final r = Responsive.of(Get.context!);

    if (client.prestamosCount > 0) {
      Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.ip(2))),
          backgroundColor: Colors.white,
          child: Padding(
            padding: EdgeInsets.all(r.wp(6)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: r.ip(7), height: r.ip(7),
                  decoration: BoxDecoration(color: const Color(0xFFFFF3E0), shape: BoxShape.circle),
                  child: Icon(Icons.warning_amber_rounded, size: r.ip(3.5), color: const Color(0xFFF57C00)),
                ),
                SizedBox(height: r.hp(2)),
                Text('No se puede eliminar',
                    style: TextStyle(fontSize: r.ip(1.9), fontWeight: FontWeight.w700, color: ColorsApp.textDark)),
                SizedBox(height: r.hp(1)),
                Text(
                  '${client.nombre} tiene ${client.prestamosCount} préstamo${client.prestamosCount > 1 ? 's' : ''} registrado${client.prestamosCount > 1 ? 's' : ''}. Cancele los préstamos antes de eliminar al cliente.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: r.ip(1.35), color: ColorsApp.textMuted, height: 1.4),
                ),
                SizedBox(height: r.hp(2.5)),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorsApp.blueNavy, elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.ip(1))),
                    ),
                    child: Text('Entendido',
                        style: TextStyle(fontSize: r.ip(1.4), fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
        barrierDismissible: true,
      );
      return;
    }
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.ip(2))),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(r.wp(6)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: r.ip(7), height: r.ip(7),
                decoration: BoxDecoration(color: ColorsApp.redBg, shape: BoxShape.circle),
                child: Icon(Icons.delete_forever_outlined,
                    size: r.ip(3.5), color: ColorsApp.redDark),
              ),
              SizedBox(height: r.hp(2)),
              Text('Eliminar cliente',
                  style: TextStyle(
                      fontSize: r.ip(1.9),
                      fontWeight: FontWeight.w700,
                      color: ColorsApp.textDark)),
              SizedBox(height: r.hp(1)),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: r.ip(3.2), height: r.ip(3.2),
                  decoration: BoxDecoration(color: ColorsApp.blueBg, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(client.initials,
                      style: TextStyle(
                          fontSize: r.ip(1.2),
                          fontWeight: FontWeight.w700,
                          color: ColorsApp.blueNavy)),
                ),
                SizedBox(width: r.wp(2)),
                Text(client.nombre,
                    style: TextStyle(
                        fontSize: r.ip(1.5),
                        fontWeight: FontWeight.w600,
                        color: ColorsApp.textDark)),
              ]),
              SizedBox(height: r.hp(1.2)),
              Text(
                'Esta acción eliminará permanentemente al cliente y no se puede deshacer.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: r.ip(1.35), color: ColorsApp.textMuted, height: 1.4),
              ),
              SizedBox(height: r.hp(2.5)),
              Obx(() => c.isDeleting.value
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: r.hp(1)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: r.ip(2.2), height: r.ip(2.2),
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: ColorsApp.redDark),
                        ),
                        SizedBox(width: r.wp(3)),
                        Text('Eliminando...',
                            style: TextStyle(
                                fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                      ],
                    ),
                  )
                : Row(children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
                          side: BorderSide(color: ColorsApp.greyInactive),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(r.ip(1))),
                        ),
                        child: Text('Cancelar',
                            style: TextStyle(
                                fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                      ),
                    ),
                    SizedBox(width: r.wp(3)),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          c.isDeleting.value = true;
                          final error = await c.deleteClient(client.id);
                          c.isDeleting.value = false;
                          Get.back();
                          if (error != null) {
                            Get.snackbar('Error', error,
                                snackPosition: SnackPosition.BOTTOM);
                          } else {
                            Get.snackbar(
                              'Eliminado',
                              '${client.nombre} fue eliminado',
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: ColorsApp.redDark,
                              colorText: Colors.white,
                              duration: const Duration(seconds: 3),
                              icon: const Icon(Icons.check_circle_outline,
                                  color: Colors.white),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsApp.redDark,
                          padding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(r.ip(1))),
                        ),
                        child: Text('Eliminar',
                            style: TextStyle(
                                fontSize: r.ip(1.4),
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                      ),
                    ),
                  ]),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  Widget _emptyState(Responsive r) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.search_off_rounded, size: r.ip(6), color: ColorsApp.greyInactive),
        SizedBox(height: r.hp(2)),
        Text('Sin resultados', style: TextStyle(
          fontSize: r.ip(1.8), fontWeight: FontWeight.w600, color: ColorsApp.textMuted)),
        SizedBox(height: r.hp(0.8)),
        Text('Prueba con otro nombre,\nDNI o cambia el filtro',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
      ]),
    );
  }
}

// ── Bottom sheet selector de cobrador ─────────────────────────────────────────
class _WorkerPickerSheet extends StatefulWidget {
  final ClientsController controller;
  const _WorkerPickerSheet({required this.controller});

  @override
  State<_WorkerPickerSheet> createState() => _WorkerPickerSheetState();
}

class _WorkerPickerSheetState extends State<_WorkerPickerSheet> {
  String _query = '';

  List<String> get _filtered => widget.controller.workers
      .where((w) => w.toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Container(
      height: r.hp(65),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(r.ip(2))),
      ),
      child: Column(children: [
        Center(
          child: Container(
            margin: EdgeInsets.only(top: r.hp(1.2)),
            width: r.wp(10), height: r.hp(0.5),
            decoration: BoxDecoration(
              color: ColorsApp.greyInactive, borderRadius: BorderRadius.circular(r.ip(1))),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(r.wp(5), r.hp(1.8), r.wp(5), r.hp(1.2)),
          child: Row(children: [
            Text('Filtrar por cobrador', style: TextStyle(
              fontSize: r.ip(1.8), fontWeight: FontWeight.w700, color: ColorsApp.textDark)),
            const Spacer(),
            GestureDetector(
              onTap: () => Get.back(),
              child: Icon(Icons.close, color: ColorsApp.textMuted, size: r.ip(2.2)),
            ),
          ]),
        ),
        Container(
          margin: EdgeInsets.fromLTRB(r.wp(4), 0, r.wp(4), r.hp(1.2)),
          decoration: BoxDecoration(
            color: ColorsApp.bgPage, borderRadius: BorderRadius.circular(r.ip(1.2)),
            border: Border.all(color: Colors.black.withValues(alpha: 0.07)),
          ),
          child: TextField(
            autofocus: true,
            onChanged: (v) => setState(() => _query = v),
            style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
            decoration: InputDecoration(
              hintText: 'Buscar cobrador…',
              hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
              prefixIcon: Icon(Icons.search, color: ColorsApp.textMuted, size: r.ip(2)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
            ),
          ),
        ),
        const Divider(height: 0, thickness: 0.5),
        Expanded(
          child: Obx(() {
            final selected = widget.controller.selectedWorker.value;
            final list     = _filtered;
            if (list.isEmpty) {
              return Center(child: Text('Sin coincidencias',
                  style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)));
            }
            return ListView.separated(
              padding: EdgeInsets.symmetric(vertical: r.hp(0.8)),
              itemCount: list.length,
              separatorBuilder: (_, __) => Divider(height: 0, thickness: 0.5,
                  indent: r.wp(5), endIndent: r.wp(5)),
              itemBuilder: (_, i) {
                final w          = list[i];
                final isSelected = selected == w;
                final isTodos    = w == 'Todos';
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: r.wp(5), vertical: r.hp(0.2)),
                  leading: isTodos
                      ? Container(
                          width: r.ip(4), height: r.ip(4),
                          decoration: BoxDecoration(color: ColorsApp.bgPage, shape: BoxShape.circle),
                          child: Icon(Icons.people_outline, size: r.ip(2), color: ColorsApp.textMuted))
                      : Container(
                          width: r.ip(4), height: r.ip(4),
                          decoration: BoxDecoration(color: ColorsApp.blueBg, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(_initials(w), style: TextStyle(
                            fontSize: r.ip(1.3), fontWeight: FontWeight.w700, color: ColorsApp.blueNavy))),
                  title: Text(isTodos ? 'Todos los cobradores' : w, style: TextStyle(
                    fontSize: r.ip(1.5),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                    color: isSelected ? ColorsApp.blueNavy : ColorsApp.textDark,
                  )),
                  trailing: isSelected
                      ? Icon(Icons.check_circle, color: ColorsApp.blueNavy, size: r.ip(2.2))
                      : null,
                  onTap: () { widget.controller.setWorker(w); Get.back(); },
                );
              },
            );
          }),
        ),
      ]),
    );
  }

  String _initials(String full) {
    final parts = full.trim().split(' ');
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : parts[0][0].toUpperCase();
  }
}
