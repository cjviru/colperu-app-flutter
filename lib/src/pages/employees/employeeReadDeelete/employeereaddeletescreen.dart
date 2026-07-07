import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../employee_model.dart';
import 'employeereaddeletecontroller.dart';

class EmployeeReadDeleteScreen extends StatelessWidget {
  EmployeeReadDeleteScreen({super.key});

  final EmployeeReadDeleteController c = Get.put(EmployeeReadDeleteController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(r),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorsApp.blueNavy,
        onPressed: () => Get.toNamed('/personal/crear'),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _searchField(r),
          _cargoFilterChips(r),
          _resultsLabel(r),
          Expanded(child: _employeeList(r)),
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
        'Personal',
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
          hintText: 'Buscar por nombre, DNI, cargo…',
          hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          prefixIcon: Icon(Icons.search, color: ColorsApp.textMuted, size: r.ip(2)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: r.hp(1.6)),
        ),
      ),
    );
  }

  // ── Chips de cargo ─────────────────────────────────────────────────────────
  Widget _cargoFilterChips(Responsive r) {
    const filters = [
      ('todos',          'Todos',          Color(0xFF1E3A5F)),
      ('Cobrador',       'Cobrador',       Color(0xFF1E40AF)),
      ('Administrador',  'Administrador',  Color(0xFFEA580C)),
    ];
    return Obx(() => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.2), r.wp(4), 0),
      child: Row(
        children: filters.map((f) {
          final selected = c.filterCargo.value == f.$1;
          return Padding(
            padding: EdgeInsets.only(right: r.wp(2)),
            child: GestureDetector(
              onTap: () => c.setCargoFilter(f.$1),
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

  // ── Etiqueta de resultados ─────────────────────────────────────────────────
  Widget _resultsLabel(Responsive r) {
    return Obx(() => Padding(
      padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(1.4), r.wp(4), r.hp(0.8)),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          '${c.filtered.length} trabajadores encontrados',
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
  Widget _employeeList(Responsive r) {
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
                onPressed: c.loadEmployees,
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
      final pairs = (list.length / 2).ceil();
      return ListView.builder(
        padding: EdgeInsets.fromLTRB(r.wp(4), 0, r.wp(4), r.hp(10)),
        itemCount: pairs,
        itemBuilder: (_, i) {
          final left  = list[i * 2];
          final right = (i * 2 + 1 < list.length) ? list[i * 2 + 1] : null;
          return Padding(
            padding: EdgeInsets.only(bottom: r.hp(1.2)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _employeeCard(r, left)),
                SizedBox(width: r.wp(3)),
                Expanded(
                  child: right != null
                      ? _employeeCard(r, right)
                      : const SizedBox(),
                ),
              ],
            ),
          );
        },
      );
    });
  }

  // ── Tarjeta ────────────────────────────────────────────────────────────────
  Widget _employeeCard(Responsive r, Employee emp) {
    final Color gradStart;
    final Color gradEnd;

    if (!emp.activo) {
      gradStart = const Color(0xFF64748B);
      gradEnd   = const Color(0xFF475569);
    } else if (emp.cargo == 'Administrador') {
      gradStart = const Color(0xFF16A34A);
      gradEnd   = const Color(0xFF15803D);
    } else {
      gradStart = ColorsApp.blueNavy;
      gradEnd   = const Color(0xFF1E40AF);
    }

    return SizedBox(
      height: r.hp(27),
      child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1)),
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
          // ── Cabecera ─────────────────────────────────────────────────────
          Container(
            height: r.hp(9.5),
            width: double.infinity,
            padding: EdgeInsets.symmetric(
                horizontal: r.wp(3), vertical: r.hp(0.8)),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [gradStart, gradEnd],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                Text(
                  emp.nombreCompleto,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: r.ip(1.45),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: r.hp(0.4)),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(2), vertical: r.hp(0.25)),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(r.ip(2)),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5), width: 1),
                  ),
                  child: Text(
                    emp.activo ? 'Activo' : 'Inactivo',
                    style: TextStyle(
                      fontSize: r.ip(1.0),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // ── Cuerpo ───────────────────────────────────────────────────────
          Flexible(
            child: Padding(
            padding: EdgeInsets.fromLTRB(
                r.wp(3), r.hp(1.1), r.wp(3), r.hp(0.9)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.work_outline,
                      size: r.ip(1.4), color: ColorsApp.textMuted),
                  SizedBox(width: r.wp(1)),
                  Expanded(
                    child: Text(emp.cargo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: r.ip(1.25), color: ColorsApp.textDark)),
                  ),
                ]),
                SizedBox(height: r.hp(0.4)),
                Row(children: [
                  Icon(Icons.badge_outlined,
                      size: r.ip(1.4), color: ColorsApp.textMuted),
                  SizedBox(width: r.wp(1)),
                  Text(emp.dni,
                      style: TextStyle(
                          fontSize: r.ip(1.25), color: ColorsApp.textMuted)),
                ]),
                if (emp.email.isNotEmpty) ...[
                  SizedBox(height: r.hp(0.4)),
                  Row(children: [
                    Icon(Icons.email_outlined,
                        size: r.ip(1.4), color: ColorsApp.textMuted),
                    SizedBox(width: r.wp(1)),
                    Expanded(
                      child: Text(emp.email,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: r.ip(1.25), color: ColorsApp.textMuted)),
                    ),
                  ]),
                ],
                if (emp.salario.isNotEmpty) ...[
                  SizedBox(height: r.hp(0.4)),
                  Row(children: [
                    Image.asset('assets/img/iconos/sol-peruano.png',
                        width: r.ip(1.4), height: r.ip(1.4)),
                    SizedBox(width: r.wp(1)),
                    Text(emp.salario,
                        style: TextStyle(
                            fontSize: r.ip(1.25),
                            fontWeight: FontWeight.w700,
                            color: ColorsApp.textDark)),
                  ]),
                ],
              ],
            ),
          ),
          ),
          // ── Fila de acciones ─────────────────────────────────────────────
          const Divider(height: 0, thickness: 0.5),
          IntrinsicHeight(
            child: Row(children: [
              Expanded(
                child: InkWell(
                  onTap: () =>
                      Get.toNamed('/personal/editar', arguments: emp),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.hp(1.1)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.edit_outlined,
                            size: r.ip(1.6), color: ColorsApp.blueNavy),
                        SizedBox(width: r.wp(1)),
                        Text('Editar',
                            style: TextStyle(
                              fontSize: r.ip(1.25),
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
                  onTap: () => _confirmDelete(emp),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: r.hp(1.1)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline,
                            size: r.ip(1.6), color: ColorsApp.redDark),
                        SizedBox(width: r.wp(1)),
                        Text('Eliminar',
                            style: TextStyle(
                              fontSize: r.ip(1.25),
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
      ),
    );
  }

  void _confirmDelete(Employee emp) {
    final r = Responsive.of(Get.context!);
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
                width: r.ip(7),
                height: r.ip(7),
                decoration: BoxDecoration(
                  color: ColorsApp.redBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.delete_forever_outlined,
                    size: r.ip(3.5), color: ColorsApp.redDark),
              ),
              SizedBox(height: r.hp(2)),
              Text('Eliminar empleado',
                  style: TextStyle(
                    fontSize: r.ip(1.9),
                    fontWeight: FontWeight.w700,
                    color: ColorsApp.textDark,
                  )),
              SizedBox(height: r.hp(1)),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: r.ip(3.2), height: r.ip(3.2),
                  decoration: BoxDecoration(
                      color: ColorsApp.blueBg, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(emp.initials,
                      style: TextStyle(
                          fontSize: r.ip(1.2),
                          fontWeight: FontWeight.w700,
                          color: ColorsApp.blueNavy)),
                ),
                SizedBox(width: r.wp(2)),
                Text(emp.nombreCompleto,
                    style: TextStyle(
                        fontSize: r.ip(1.5),
                        fontWeight: FontWeight.w600,
                        color: ColorsApp.textDark)),
              ]),
              SizedBox(height: r.hp(1.2)),
              Text(
                'Esta acción eliminará permanentemente al empleado y no se puede deshacer.',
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
                          final error = await c.delete(emp.id);
                          c.isDeleting.value = false;
                          Get.back();
                          if (error != null) {
                            Get.snackbar('Error', error,
                                snackPosition: SnackPosition.BOTTOM);
                          } else {
                            Get.snackbar(
                              'Eliminado',
                              '${emp.nombreCompleto} fue eliminado',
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

  // ── Estado vacío ───────────────────────────────────────────────────────────
  Widget _emptyState(Responsive r) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_search_outlined,
              size: r.ip(6), color: ColorsApp.greyInactive),
          SizedBox(height: r.hp(2)),
          Text('Sin resultados',
              style: TextStyle(
                  fontSize: r.ip(1.8),
                  fontWeight: FontWeight.w600,
                  color: ColorsApp.textMuted)),
          SizedBox(height: r.hp(0.8)),
          Text('Prueba con otro nombre,\nDNI o cargo',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
        ],
      ),
    );
  }
}
