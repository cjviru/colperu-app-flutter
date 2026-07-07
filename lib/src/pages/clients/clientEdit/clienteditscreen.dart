import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'clienteditcontroller.dart';

class ClientEditScreen extends StatelessWidget {
  ClientEditScreen({super.key});

  final ClientEditController c = Get.put(ClientEditController());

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
              _sectionLabel(r, 'Datos personales'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _field(r, controller: c.nombresCtrl,   label: 'Nombres',         hint: 'Ej. Rosa María',   icon: Icons.person_outline,        required: true),
                _divider(),
                _field(r, controller: c.apellidosCtrl, label: 'Apellidos',        hint: 'Ej. Huanca López', icon: Icons.person_outline,        required: true),
                _divider(),
                _field(r, controller: c.dniCtrl,       label: 'DNI',             hint: '8 dígitos',        icon: Icons.badge_outlined,        required: true, keyboardType: TextInputType.number, maxLength: 8),
                _divider(),
                _field(r, controller: c.telefonoCtrl,  label: 'Teléfono',        hint: '9 dígitos',        icon: Icons.phone_outlined,        required: true, keyboardType: TextInputType.phone,  maxLength: 9),
                _divider(),
                _field(r, controller: c.direccionCtrl, label: 'Dirección',       hint: 'Av. Ejemplo 123',  icon: Icons.location_on_outlined),
              ]),
              SizedBox(height: r.hp(2)),
              _sectionLabel(r, 'Cobrador asignado'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _cobradorSelector(r),
              ]),
              SizedBox(height: r.hp(3)),
              _saveButton(r),
              SizedBox(height: r.hp(2)),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(Responsive r) => AppBar(
    backgroundColor: ColorsApp.blueNavy, elevation: 0,
    toolbarHeight: r.hp(7),
    leading: Obx(() => IconButton(
      icon: Icon(Icons.arrow_back_ios_new,
          color: c.isLoading.value ? Colors.white38 : Colors.white),
      onPressed: c.isLoading.value ? null : () => Get.back(),
    )),
    title: Text('Editar cliente', style: TextStyle(
      color: Colors.white, fontSize: r.ip(2), fontWeight: FontWeight.w700)),
  );

  Widget _sectionLabel(Responsive r, String text) => Text(text,
    style: TextStyle(fontSize: r.ip(1.4), fontWeight: FontWeight.w600,
        color: ColorsApp.textMuted, letterSpacing: 0.5));

  Widget _card(Responsive r, {required List<Widget> children}) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(r.ip(1.4)),
      border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
    ),
    child: Column(children: children),
  );

  Widget _divider() => const Divider(height: 0, thickness: 0.5, indent: 16, endIndent: 16);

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
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(0.4)),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          labelText: label, hintText: hint,
          prefixIcon: Icon(icon, size: r.ip(2), color: ColorsApp.textMuted),
          border: InputBorder.none,
          labelStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.greyInactive),
          counterText: '',
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Campo requerido' : null
            : null,
      ),
    );
  }

  Widget _cobradorSelector(Responsive r) {
    return Obx(() {
      final items = c.cobradores;
      final value = c.cobrador.value.isEmpty || !items.contains(c.cobrador.value)
          ? (items.isNotEmpty ? items.first : null)
          : c.cobrador.value;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.4)),
        child: Row(children: [
          Icon(Icons.person_pin_outlined, size: r.ip(2), color: ColorsApp.textMuted),
          SizedBox(width: r.wp(3)),
          Expanded(
            child: items.isEmpty
                ? Text('Cargando cobradores...',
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

  Widget _saveButton(Responsive r) => Obx(() => SizedBox(
    width: double.infinity, height: r.hp(6.5),
    child: ElevatedButton(
      onPressed: c.isLoading.value ? null : () => c.saveChanges(),
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorsApp.blueNavy, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.ip(1.4))),
      ),
      child: c.isLoading.value
          ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)
          : Text('Guardar cambios', style: TextStyle(
              fontSize: r.ip(1.7), fontWeight: FontWeight.w600, color: Colors.white)),
    ),
  ));
}
