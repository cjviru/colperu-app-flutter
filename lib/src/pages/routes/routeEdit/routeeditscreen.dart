import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../routesList/routeslistcontroller.dart';
import 'routeeditcontroller.dart';

class RouteEditScreen extends StatelessWidget {
  RouteEditScreen({super.key});

  final RouteEditController c = Get.put(RouteEditController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(r),
      body: Form(
        key: c.formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(r.wp(4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(r, 'Información de la ruta'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _field(r,
                    controller: c.nombreCtrl,
                    label: 'Ruta',
                    hint: 'Ingrese el nombre de la ruta',
                    icon: Icons.alt_route,
                    required: true),
                _divider(),
                _field(r,
                    controller: c.zonaCtrl,
                    label: 'Dirección',
                    hint: 'Ingrese la dirección',
                    icon: Icons.location_on_outlined,
                    required: true),
                _divider(),
                _field(r,
                    controller: c.descripcionCtrl,
                    label: 'Descripción y referencias',
                    hint: 'Breve descripción o referencias (opcional)',
                    icon: Icons.notes_outlined),
                _divider(),
                _activaSwitch(r),
              ]),
              SizedBox(height: r.hp(2.5)),
              _sectionLabel(r, 'Trabajadores asignados'),
              SizedBox(height: r.hp(1.2)),
              _workersCard(r),
              SizedBox(height: r.hp(3)),
              _saveButton(r),
              SizedBox(height: r.hp(2)),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(Responsive r) {
    return AppBar(
      backgroundColor: ColorsApp.blueNavy,
      elevation: 0,
      toolbarHeight: r.hp(7),
      leading: Obx(() => IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: c.isSaving.value ? null : () => Get.back(),
      )),
      title: Text(
        'Editar ruta',
        style: TextStyle(
          color: Colors.white,
          fontSize: r.ip(2),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Helpers de layout ──────────────────────────────────────────────────────
  Widget _sectionLabel(Responsive r, String text) => Row(
        children: [
          Container(
            width: 3,
            height: r.ip(2),
            decoration: BoxDecoration(
              color: ColorsApp.purpleText,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: r.wp(2)),
          Text(
            text,
            style: TextStyle(
              fontSize: r.ip(1.5),
              fontWeight: FontWeight.w600,
              color: ColorsApp.textDark,
            ),
          ),
        ],
      );

  Widget _card(Responsive r, {required List<Widget> children}) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(r.ip(1.4)),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        ),
        child: Column(children: children),
      );

  Widget _divider() =>
      const Divider(height: 0, thickness: 0.5, indent: 16, endIndent: 16);

  // ── Campo de texto ─────────────────────────────────────────────────────────
  Widget _field(
    Responsive r, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(0.4)),
      child: TextFormField(
        controller: controller,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: r.ip(2), color: ColorsApp.textMuted),
          border: InputBorder.none,
          labelStyle:
              TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          hintStyle:
              TextStyle(fontSize: r.ip(1.4), color: ColorsApp.greyInactive),
        ),
        validator: required
            ? (v) =>
                (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
            : null,
      ),
    );
  }

  // ── Switch activa ──────────────────────────────────────────────────────────
  Widget _activaSwitch(Responsive r) {
    return Obx(() => Padding(
          padding:
              EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1)),
          child: Row(
            children: [
              Icon(Icons.toggle_on_outlined,
                  size: r.ip(2), color: ColorsApp.textMuted),
              SizedBox(width: r.wp(3)),
              Expanded(
                child: Text('Ruta activa',
                    style: TextStyle(
                        fontSize: r.ip(1.5), color: ColorsApp.textDark)),
              ),
              Switch(
                value: c.activa.value,
                activeThumbColor: ColorsApp.blueNavy,
                onChanged: c.setActiva,
              ),
            ],
          ),
        ));
  }

  // ── Selección de trabajadores ──────────────────────────────────────────────
  Widget _workersCard(Responsive r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(0.6)),
          child: TextField(
            onChanged: c.setWorkerSearch,
            style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
            decoration: InputDecoration(
              hintText: 'Buscar trabajador…',
              hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
              prefixIcon: Icon(Icons.search, color: ColorsApp.textMuted, size: r.ip(2)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
            ),
          ),
        ),
        const Divider(height: 0, thickness: 0.5),
        Obx(() {
          final listCtrl = Get.find<RoutesListController>();
          if (listCtrl.isLoadingEmployees.value) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: r.hp(3)),
              child: const Center(child: CircularProgressIndicator()),
            );
          }
          final workers = c.filteredWorkers;
          if (listCtrl.availableWorkers.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: r.hp(2.5)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.people_outline, size: r.ip(3.5), color: ColorsApp.greyInactive),
                SizedBox(height: r.hp(1)),
                Text('No hay cobradores disponibles',
                    style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                TextButton.icon(
                  onPressed: listCtrl.loadEmployees,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ]),
            );
          }
          if (workers.isEmpty) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: r.hp(2.5)),
              child: Text('Sin resultados',
                  style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
            );
          }
          return Column(
            children: List.generate(workers.length, (i) {
              final worker   = workers[i];
              final isLast   = i == workers.length - 1;
              final selected = c.selectedWorkers.contains(worker);
              return Column(children: [
                InkWell(
                  borderRadius: BorderRadius.circular(r.ip(1.4)),
                  onTap: () => c.toggleWorker(worker),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: r.wp(4), vertical: r.hp(1.2)),
                    child: Row(children: [
                      Container(
                        width: r.ip(4),
                        height: r.ip(4),
                        decoration: BoxDecoration(
                          color: selected ? ColorsApp.blueNavy : ColorsApp.bgPage,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _initials(worker),
                          style: TextStyle(
                            fontSize: r.ip(1.2),
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : ColorsApp.textMuted,
                          ),
                        ),
                      ),
                      SizedBox(width: r.wp(3)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(worker,
                                style: TextStyle(
                                  fontSize: r.ip(1.5),
                                  color: ColorsApp.textDark,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                )),
                            if (c.assignedRoute(worker) != null)
                              Row(children: [
                                Icon(Icons.alt_route, size: r.ip(1.2), color: ColorsApp.orangeDark),
                                SizedBox(width: r.wp(1)),
                                Text(c.assignedRoute(worker)!,
                                    style: TextStyle(
                                        fontSize: r.ip(1.2), color: ColorsApp.orangeDark)),
                              ]),
                          ],
                        ),
                      ),
                      Checkbox(
                        value: selected,
                        activeColor: ColorsApp.blueNavy,
                        onChanged: (_) => c.toggleWorker(worker),
                      ),
                    ]),
                  ),
                ),
                if (!isLast)
                  const Divider(height: 0, thickness: 0.5, indent: 16, endIndent: 16),
              ]);
            }),
          );
        }),
      ]),
    );
  }

  String _initials(String nombre) {
    final parts = nombre.trim().split(' ');
    return parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : nombre[0].toUpperCase();
  }

  // ── Botón guardar ──────────────────────────────────────────────────────────
  Widget _saveButton(Responsive r) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: r.hp(6.5),
      child: ElevatedButton(
        onPressed: c.isSaving.value ? null : c.saveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsApp.blueNavy,
          disabledBackgroundColor: ColorsApp.blueNavy.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.ip(1.4)),
          ),
          elevation: 0,
        ),
        child: c.isSaving.value
            ? SizedBox(
                width: r.ip(2.2),
                height: r.ip(2.2),
                child: const CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white),
              )
            : Text(
                'Guardar cambios',
                style: TextStyle(
                  fontSize: r.ip(1.7),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    ));
  }
}
