import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'employeeeditcontroller.dart';

class EmployeeEditScreen extends StatelessWidget {
  EmployeeEditScreen({super.key});

  final EmployeeEditController c = Get.put(EmployeeEditController());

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
                _field(r, controller: c.nombreCtrl,   label: 'Nombre',   hint: 'Ej. Luis',     icon: Icons.person_outline,       required: true),
                _divider(),
                _field(r, controller: c.apellidoCtrl, label: 'Apellido', hint: 'Ej. Mamani',   icon: Icons.person_outline,       required: true),
                _divider(),
                _field(r, controller: c.dniCtrl,      label: 'DNI',      hint: '8 dígitos',    icon: Icons.badge_outlined,       required: true, keyboardType: TextInputType.number, maxLength: 8),
                _divider(),
                _field(r, controller: c.telefonoCtrl, label: 'Teléfono', hint: '9 dígitos',    icon: Icons.phone_outlined,       required: true, keyboardType: TextInputType.phone,  maxLength: 9),
              ]),
              SizedBox(height: r.hp(2)),
              _sectionLabel(r, 'Acceso al sistema'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _field(r, controller: c.emailCtrl,    label: 'Correo',     hint: 'usuario@colperu.pe',   icon: Icons.email_outlined,  required: true, keyboardType: TextInputType.emailAddress),
                _divider(),
                Obx(() => _field(r,
                  controller: c.passwordCtrl,
                  label: 'Nueva contraseña',
                  hint: 'Dejar vacío para no cambiar',
                  icon: Icons.lock_outline,
                  obscure: !c.passwordVisible.value,
                  suffix: IconButton(
                    icon: Icon(
                      c.passwordVisible.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: ColorsApp.greyInactive,
                      size: r.ip(2.2),
                    ),
                    onPressed: () => c.passwordVisible.value = !c.passwordVisible.value,
                  ),
                )),
                _divider(),
                _rolSelector(r),
              ]),
              SizedBox(height: r.hp(2)),
              _sectionLabel(r, 'Información laboral'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _field(r, controller: c.salarioCtrl, label: 'Salario', hint: 'Ej. 1800', icon: Icons.attach_money_outlined, keyboardType: TextInputType.number),
                _divider(),
                _activoSwitch(r),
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
        'Editar empleado',
        style: TextStyle(
          color: Colors.white,
          fontSize: r.ip(2),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Helpers de layout ──────────────────────────────────────────────────────
  Widget _sectionLabel(Responsive r, String text) => Text(
    text,
    style: TextStyle(
      fontSize: r.ip(1.4),
      fontWeight: FontWeight.w600,
      color: ColorsApp.textMuted,
      letterSpacing: 0.5,
    ),
  );

  Widget _card(Responsive r, {required List<Widget> children}) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(r.ip(1.4)),
      border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
    ),
    child: Column(children: children),
  );

  Widget _divider() => const Divider(height: 0, thickness: 0.5, indent: 16, endIndent: 16);

  // ── Campo de texto ─────────────────────────────────────────────────────────
  Widget _field(
    Responsive r, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
    bool obscure  = false,
    Widget? suffix,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(0.4)),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscure,
        maxLength: maxLength,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, size: r.ip(2), color: ColorsApp.textMuted),
          suffixIcon: suffix,
          border: InputBorder.none,
          errorStyle: TextStyle(fontSize: r.ip(1.2), color: Colors.red.shade600),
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

  // ── Selector de rol ────────────────────────────────────────────────────────
  Widget _rolSelector(Responsive r) {
    return Obx(() => Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.4)),
      child: Row(children: [
        Icon(Icons.admin_panel_settings_outlined, size: r.ip(2), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(3)),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: c.rol.value,
              isExpanded: true,
              style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
              items: c.roles.map((rol) => DropdownMenuItem(
                value: rol,
                child: Text(rol == 'admin' ? 'Administrador' : 'Cobrador'),
              )).toList(),
              onChanged: (v) { if (v != null) c.setRol(v); },
            ),
          ),
        ),
      ]),
    ));
  }


  // ── Switch activo ──────────────────────────────────────────────────────────
  Widget _activoSwitch(Responsive r) {
    return Obx(() => Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1)),
      child: Row(
        children: [
          Icon(Icons.toggle_on_outlined, size: r.ip(2), color: ColorsApp.textMuted),
          SizedBox(width: r.wp(3)),
          Expanded(
            child: Text('Estado activo',
                style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark)),
          ),
          Switch(
            value: c.activo.value,
            activeThumbColor: ColorsApp.blueNavy,
            onChanged: c.setActivo,
          ),
        ],
      ),
    ));
  }

  // ── Botón guardar ──────────────────────────────────────────────────────────
  Widget _saveButton(Responsive r) {
    return Obx(() => SizedBox(
      width: double.infinity,
      height: r.hp(6.5),
      child: ElevatedButton(
        onPressed: c.isLoading.value ? null : () => c.saveChanges(),
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsApp.blueNavy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.ip(1.4)),
          ),
          elevation: 0,
        ),
        child: c.isLoading.value
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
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
