import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../ruta_model.dart';
import 'routeslistcontroller.dart';

class RoutesListScreen extends StatelessWidget {
  RoutesListScreen({super.key});

  final RoutesListController c = Get.put(RoutesListController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(r),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorsApp.blueNavy,
        onPressed: () => Get.toNamed('/rutas/crear'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _searchField(r),
          _filterChips(r),
          _resultsLabel(r),
          Expanded(child: _routeList(r)),
        ],
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(Responsive r) {
    return AppBar(
      backgroundColor: ColorsApp.blueNavy,
      elevation: 0,
      toolbarHeight: r.hp(7),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'Rutas',
        style: TextStyle(
          color: Colors.white,
          fontSize: r.ip(2),
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        Obx(() => Container(
          margin: EdgeInsets.only(right: r.wp(4)),
          padding: EdgeInsets.symmetric(
              horizontal: r.wp(2.5), vertical: r.hp(0.4)),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(r.ip(1)),
          ),
          child: Text(
            '${c.filtered.length} total',
            style: TextStyle(color: Colors.white, fontSize: r.ip(1.3)),
          ),
        )),
      ],
    );
  }

  // ── Buscador ───────────────────────────────────────────────────────────────
  Widget _searchField(Responsive r) {
    return Container(
      margin: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.8), r.wp(4), 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: TextField(
        onChanged: c.setSearch,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          hintText: 'Buscar por ruta, dirección o trabajador…',
          hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          prefixIcon:
              Icon(Icons.search, color: ColorsApp.textMuted, size: r.ip(2)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: r.hp(1.6)),
        ),
      ),
    );
  }

  // ── Chips de filtro ────────────────────────────────────────────────────────
  Widget _filterChips(Responsive r) {
    const filters = [
      ('todas',    'Todas',    Color(0xFF1E3A5F)),
      ('activa',   'Activas',  Color(0xFF16A34A)),
      ('inactiva', 'Inactivas', Color(0xFF64748B)),
    ];
    return Obx(() => Padding(
      padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.2), r.wp(4), 0),
      child: Row(
        children: filters.map((f) {
          final selected = c.filterStatus.value == f.$1;
          return Padding(
            padding: EdgeInsets.only(right: r.wp(2)),
            child: GestureDetector(
              onTap: () => c.setFilter(f.$1),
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
                        : Colors.black.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  f.$2,
                  style: TextStyle(
                    fontSize: r.ip(1.3),
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : ColorsApp.textMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ));
  }

  // ── Etiqueta de resultados ─────────────────────────────────────────────────
  Widget _resultsLabel(Responsive r) {
    return Obx(() => Padding(
      padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.4), r.wp(4), r.hp(0.8)),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '${c.filtered.length} rutas encontradas',
          style: TextStyle(
            fontSize: r.ip(1.3),
            color: ColorsApp.textMuted,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ));
  }

  // ── Lista ──────────────────────────────────────────────────────────────────
  Widget _routeList(Responsive r) {
    return Obx(() {
      if (c.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (c.errorMsg.value.isNotEmpty) {
        return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.cloud_off_outlined, size: r.ip(5), color: ColorsApp.greyInactive),
            SizedBox(height: r.hp(1.5)),
            Text(c.errorMsg.value,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
            SizedBox(height: r.hp(1.5)),
            TextButton.icon(
              onPressed: c.loadRoutes,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ]),
        );
      }
      final list = c.filtered;
      if (list.isEmpty) return _emptyState(r);
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(r.wp(4), 0, r.wp(4), r.hp(12)),
        itemCount: list.length,
        separatorBuilder: (_, __) => SizedBox(height: r.hp(1.2)),
        itemBuilder: (_, i) => _routeCard(r, list[i]),
      );
    });
  }

  // ── Tarjeta de ruta ────────────────────────────────────────────────────────
  Widget _routeCard(Responsive r, Ruta ruta) {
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
          // ── Cabecera con gradiente ──────────────────────────────────────
          Container(
            padding: EdgeInsets.only(
                top: r.hp(1.6), bottom: r.hp(1.6), left: r.wp(0), right: r.wp(4)),
            decoration: BoxDecoration(
              gradient: ruta.activa
                  ? LinearGradient(
                      colors: [
                        const Color(0xFF16A34A),
                        const Color(0xFF15803D),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                  : LinearGradient(
                      colors: [
                        const Color(0xFF64748B),
                        const Color(0xFF475569),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
            ),
            child: Row(
              children: [
                
                SizedBox(width: r.wp(4)),
                Expanded(
                  child: Text(
                    ruta.ruta,
                    style: TextStyle(
                      fontSize: r.ip(1.7),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: r.wp(2)),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(2.5), vertical: r.hp(0.4)),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(r.ip(2)),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5), width: 1),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: r.ip(0.7),
                      height: r.ip(0.7),
                      decoration: BoxDecoration(
                        color: ruta.activa
                            ? const Color(0xFF4ADE80)
                            : Colors.white.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: r.wp(1.2)),
                    Text(
                      ruta.activa ? 'Activa' : 'Inactiva',
                      style: TextStyle(
                        fontSize: r.ip(1.1),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ),
          // ── Cuerpo ─────────────────────────────────────────────────────
          Padding(
            padding: EdgeInsets.fromLTRB(
                r.wp(4), r.hp(1.4), r.wp(4), r.hp(1.2)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.location_on_outlined,
                      size: r.ip(1.6), color: ColorsApp.purpleText),
                  SizedBox(width: r.wp(1.5)),
                  Expanded(
                    child: Text(
                      ruta.direccion,
                      style: TextStyle(
                          fontSize: r.ip(1.4), color: ColorsApp.textDark),
                    ),
                  ),
                ]),
                if (ruta.descripcionReferencias.isNotEmpty) ...[
                  SizedBox(height: r.hp(0.6)),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.notes_outlined,
                        size: r.ip(1.6), color: ColorsApp.textMuted),
                    SizedBox(width: r.wp(1.5)),
                    Expanded(
                      child: Text(
                        ruta.descripcionReferencias,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: r.ip(1.3), color: ColorsApp.textMuted),
                      ),
                    ),
                  ]),
                ],
                SizedBox(height: r.hp(0.8)),
                Row(children: [
                  Icon(Icons.people_outline,
                      size: r.ip(1.6), color: ColorsApp.textMuted),
                  SizedBox(width: r.wp(1.5)),
                  Text(
                    '${ruta.trabajadores.length} cobrador${ruta.trabajadores.length == 1 ? '' : 'es'} asignado${ruta.trabajadores.length == 1 ? '' : 's'}',
                    style: TextStyle(
                        fontSize: r.ip(1.3), color: ColorsApp.textMuted),
                  ),
                ]),
                if (ruta.trabajadores.isNotEmpty) ...[
                  SizedBox(height: r.hp(1)),
                  Wrap(
                    spacing: r.wp(2),
                    runSpacing: r.hp(0.6),
                    children: ruta.trabajadores
                        .map((t) => _workerChip(r, t))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
          // ── Fila de acciones ────────────────────────────────────────────
          const Divider(height: 0, thickness: 0.5),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () =>
                        Get.toNamed('/rutas/editar', arguments: ruta),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit_outlined,
                              size: r.ip(1.8), color: ColorsApp.blueNavy),
                          SizedBox(width: r.wp(1.5)),
                          Text(
                            'Editar',
                            style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w600,
                              color: ColorsApp.blueNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                VerticalDivider(width: 0, thickness: 0.5),
                Expanded(
                  child: InkWell(
                    onTap: () => _confirmDelete(ruta),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete_outline,
                              size: r.ip(1.8), color: ColorsApp.redDark),
                          SizedBox(width: r.wp(1.5)),
                          Text(
                            'Eliminar',
                            style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w600,
                              color: ColorsApp.redDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _workerChip(Responsive r, String nombre) {
    final initials = nombre.trim().split(' ').length >= 2
        ? '${nombre.split(' ')[0][0]}${nombre.split(' ')[1][0]}'.toUpperCase()
        : nombre[0].toUpperCase();
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: r.wp(2.5), vertical: r.hp(0.5)),
      decoration: BoxDecoration(
        color: ColorsApp.bgPage,
        borderRadius: BorderRadius.circular(r.ip(2)),
        border: Border.all(color: ColorsApp.greyInactive),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: r.ip(2),
          height: r.ip(2),
          decoration: BoxDecoration(
              color: ColorsApp.blueNavy, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(initials,
              style: TextStyle(
                  fontSize: r.ip(0.9),
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
        SizedBox(width: r.wp(1.5)),
        Text(nombre,
            style:
                TextStyle(fontSize: r.ip(1.2), color: ColorsApp.textDark)),
      ]),
    );
  }

  void _confirmDelete(Ruta ruta) {
    final r = Responsive.of(Get.context!);
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.ip(2))),
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(r.wp(6)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: r.ip(7), height: r.ip(7),
              decoration: BoxDecoration(color: ColorsApp.redBg, shape: BoxShape.circle),
              child: Icon(Icons.delete_forever_outlined,
                  size: r.ip(3.5), color: ColorsApp.redDark),
            ),
            SizedBox(height: r.hp(2)),
            Text('Eliminar ruta',
                style: TextStyle(
                    fontSize: r.ip(1.9),
                    fontWeight: FontWeight.w700,
                    color: ColorsApp.textDark)),
            SizedBox(height: r.hp(1)),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: r.ip(3.2), height: r.ip(3.2),
                decoration: BoxDecoration(color: ColorsApp.purpleBg, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon(Icons.alt_route, size: r.ip(1.8), color: ColorsApp.purpleText),
              ),
              SizedBox(width: r.wp(2)),
              Text(ruta.ruta,
                  style: TextStyle(
                      fontSize: r.ip(1.5),
                      fontWeight: FontWeight.w600,
                      color: ColorsApp.textDark)),
            ]),
            SizedBox(height: r.hp(1.2)),
            Text(
              'Esta acción eliminará permanentemente la ruta y no se puede deshacer.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: r.ip(1.35), color: ColorsApp.textMuted, height: 1.4),
            ),
            SizedBox(height: r.hp(2.5)),
            Obx(() => c.isDeleting.value
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: r.hp(1)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SizedBox(
                      width: r.ip(2.2), height: r.ip(2.2),
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: ColorsApp.redDark),
                    ),
                    SizedBox(width: r.wp(3)),
                    Text('Eliminando...',
                        style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                  ]),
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
                          style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                    ),
                  ),
                  SizedBox(width: r.wp(3)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await c.deleteRuta(ruta.id);
                        Get.back();
                        Get.snackbar(
                          'Eliminada',
                          '${ruta.ruta} fue eliminada',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: ColorsApp.redDark,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 3),
                          icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                        );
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
          ]),
        ),
      ),
      barrierDismissible: true,
    );
  }

  // ── Estado vacío ───────────────────────────────────────────────────────────
  Widget _emptyState(Responsive r) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: r.ip(11),
            height: r.ip(11),
            decoration: BoxDecoration(
              color: ColorsApp.purpleBg,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.alt_route,
                size: r.ip(5.5), color: ColorsApp.purpleText),
          ),
          SizedBox(height: r.hp(2.5)),
          Text('Sin rutas registradas',
              style: TextStyle(
                  fontSize: r.ip(1.9),
                  fontWeight: FontWeight.w700,
                  color: ColorsApp.textDark)),
          SizedBox(height: r.hp(0.8)),
          Text(
            'Toca el botón + para crear\ntu primera ruta',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: r.ip(1.4),
                color: ColorsApp.textMuted,
                height: 1.5),
          ),
        ],
      ),
    );
  }
}
