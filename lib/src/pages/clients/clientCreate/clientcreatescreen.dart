import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'clientcreatecontroller.dart';

class ClientCreateScreen extends StatelessWidget {
  ClientCreateScreen({super.key});

  final ClientCreateController c = Get.put(ClientCreateController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(r),
      body: Form(
        key: c.formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(2), r.wp(4), r.hp(2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionLabel(r, Icons.person_outline, 'Datos personales'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _field(r, controller: c.nombresCtrl,   label: 'Nombres',   hint: 'Ingrese sus nombres',   icon: Icons.drive_file_rename_outline, required: true),
                _divider(r),
                _field(r, controller: c.apellidosCtrl, label: 'Apellidos', hint: 'Ingrese sus apellidos', icon: Icons.edit,            required: true),
                _divider(r),
                _field(r, controller: c.dniCtrl,       label: 'DNI',       hint: '8 dígitos',        icon: Icons.badge_outlined,     required: true, keyboardType: TextInputType.number, maxLength: 8),
                _divider(r),
                _field(r, controller: c.telefonoCtrl,  label: 'Teléfono',  hint: '9 dígitos',        icon: Icons.phone_outlined,     required: true, keyboardType: TextInputType.phone,  maxLength: 9),
                _divider(r),
                _field(r, controller: c.direccionCtrl, label: 'Dirección', hint: 'Av. Ejemplo 123',  icon: Icons.location_on_outlined),
              ]),
              SizedBox(height: r.hp(2.5)),
              _sectionLabel(r, Icons.assignment_ind_outlined, 'Cobrador asignado'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [_cobradorSelector(r)]),
              SizedBox(height: r.hp(3.5)),
              _saveButton(r),
              SizedBox(height: r.hp(2)),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar con gradiente ───────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(Responsive r) => AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    flexibleSpace: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ),
    toolbarHeight: r.hp(8),
    leading: Obx(() => IconButton(
      icon: Icon(Icons.arrow_back_ios_new,
          color: c.isLoading.value ? Colors.white38 : Colors.white),
      onPressed: c.isLoading.value ? null : () => Get.back(),
    )),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Nuevo cliente', style: TextStyle(
          color: Colors.white, fontSize: r.ip(2), fontWeight: FontWeight.w700)),
        Text('Completa los datos del cliente', style: TextStyle(
          color: Colors.white70, fontSize: r.ip(1.25))),
      ],
    ),
  );

  // ── Etiqueta de sección con barra de acento ────────────────────────────────
  Widget _sectionLabel(Responsive r, IconData icon, String text) => Row(
    children: [
      Container(
        width: r.ip(3.2), height: r.ip(3.2),
        decoration: BoxDecoration(
          color: ColorsApp.blueBg,
          borderRadius: BorderRadius.circular(r.ip(0.7)),
        ),
        child: Icon(icon, size: r.ip(1.8), color: ColorsApp.blueNavy),
      ),
      SizedBox(width: r.wp(2.5)),
      Text(text, style: TextStyle(
        fontSize: r.ip(1.5), fontWeight: FontWeight.w700,
        color: ColorsApp.textDark)),
    ],
  );

  // ── Tarjeta de sección ────────────────────────────────────────────────────
  Widget _card(Responsive r, {required List<Widget> children}) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(r.ip(1.4)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: r.ip(1.5),
          offset: Offset(0, r.hp(0.4)),
        ),
      ],
    ),
    child: Column(children: children),
  );

  Widget _divider(Responsive r) => Divider(
    height: 0, thickness: 0.5,
    indent: r.wp(14), endIndent: r.wp(4),
    color: Colors.black.withValues(alpha: 0.06),
  );

  // ── Campo de texto con ícono en fondo coloreado ───────────────────────────
  Widget _field(Responsive r, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(3.5), vertical: r.hp(0.3)),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Padding(
            padding: EdgeInsets.all(r.wp(2.2)),
            child: Container(
              padding: EdgeInsets.all(r.wp(1.8)),
              decoration: BoxDecoration(
                color: ColorsApp.blueBg,
                borderRadius: BorderRadius.circular(r.ip(0.6)),
              ),
              child: Icon(icon, size: r.ip(1.7), color: ColorsApp.blueNavy),
            ),
          ),
          border: InputBorder.none,
          labelStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.greyInactive),
          counterText: '',
          errorStyle: TextStyle(fontSize: r.ip(1.2), color: ColorsApp.redDark),
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
            : null,
      ),
    );
  }

  // ── Selector de cobrador ──────────────────────────────────────────────────
  Widget _cobradorSelector(Responsive r) {
    return Obx(() {
      final items = c.cobradores;
      final value = c.cobrador.value.isEmpty || !items.contains(c.cobrador.value)
          ? (items.isNotEmpty ? items.first : null)
          : c.cobrador.value;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: r.wp(3.5), vertical: r.hp(1.2)),
        child: Row(children: [
          Padding(
            padding: EdgeInsets.only(right: r.wp(3)),
            child: Container(
              padding: EdgeInsets.all(r.wp(1.8)),
              decoration: BoxDecoration(
                color: ColorsApp.blueBg,
                borderRadius: BorderRadius.circular(r.ip(0.6)),
              ),
              child: Icon(Icons.person_pin_outlined,
                  size: r.ip(1.7), color: ColorsApp.blueNavy),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Text('Cargando cobradores…',
                    style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textMuted))
                : DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: value,
                      isExpanded: true,
                      style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
                      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                      onChanged: (v) { if (v != null) c.setCobrador(v); },
                    ),
                  ),
          ),
        ]),
      );
    });
  }

  // ── Botón guardar con gradiente ───────────────────────────────────────────
  Widget _saveButton(Responsive r) => Obx(() {
    final loading = c.isLoading.value;
    return Container(
      width: double.infinity,
      height: r.hp(6.5),
      decoration: BoxDecoration(
        gradient: loading
            ? null
            : const LinearGradient(
                colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
        color: loading ? ColorsApp.greyInactive : null,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        boxShadow: loading
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1565C0).withValues(alpha: 0.35),
                  blurRadius: r.ip(1.5),
                  offset: Offset(0, r.hp(0.5)),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(r.ip(1.4)),
          onTap: loading ? null : () => c.save(),
          child: Center(
            child: loading
                ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.check_circle_outline,
                        color: Colors.white, size: r.ip(2.1)),
                    SizedBox(width: r.wp(2)),
                    Text('Guardar cliente', style: TextStyle(
                      fontSize: r.ip(1.7), fontWeight: FontWeight.w700,
                      color: Colors.white, letterSpacing: 0.3)),
                  ]),
          ),
        ),
      ),
    );
  });
}
