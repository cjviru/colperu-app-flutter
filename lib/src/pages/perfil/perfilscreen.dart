import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'perfilcontroller.dart';
import 'terminos_screen.dart';

class PerfilScreen extends StatelessWidget {
  PerfilScreen({super.key});

  final PerfilController c = Get.put(PerfilController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      body: CustomScrollView(
        slivers: [
          _buildHeader(r),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(r.wp(4)),
              child: Column(
                children: [
                  SizedBox(height: r.hp(1)),
                  _section(r, 'Información personal', [
                    _infoTile(r,
                        icon: Icons.person_outline,
                        label: 'Nombre',
                        valueObs: c.nombre),
                    _infoTile(r,
                        icon: Icons.badge_outlined,
                        label: 'DNI',
                        valueObs: c.dni),
                    _infoTile(r,
                        icon: Icons.email_outlined,
                        label: 'Correo',
                        valueObs: c.email),
                    _infoTile(r,
                        icon: Icons.phone_outlined,
                        label: 'Teléfono',
                        valueObs: c.telefono,
                        isLast: true),
                  ], accentColor: ColorsApp.blueNavy),
                  SizedBox(height: r.hp(2)),
                  _section(r, 'Seguridad', [
                    _actionTile(r,
                        icon: Icons.lock_outline,
                        label: 'Cambiar contraseña',
                        onTap: () => _showChangePasswordDialog(context, r),
                        iconBgColor: ColorsApp.orangeBg,
                        iconColor: const Color(0xFFEA580C),
                        isLast: true),
                  ], accentColor: const Color(0xFFEA580C)),
                  SizedBox(height: r.hp(2)),
                  _section(r, 'Acerca de', [
                    _actionTile(r,
                        icon: Icons.info_outline,
                        label: 'Versión de la app',
                        trailing: Text('v1.0.0',
                            style: TextStyle(
                                fontSize: r.ip(1.4),
                                color: ColorsApp.textMuted)),
                        iconBgColor: ColorsApp.purpleBg,
                        iconColor: ColorsApp.purpleText,
                        onTap: () {}),
                    _actionTile(r,
                        icon: Icons.description_outlined,
                        label: 'Términos y condiciones',
                        iconBgColor: ColorsApp.purpleBg,
                        iconColor: ColorsApp.purpleText,
                        onTap: () => Get.to(() => const TerminosScreen()),
                        isLast: true),
                  ], accentColor: ColorsApp.purpleText),
                  SizedBox(height: r.hp(3)),
                  _logoutButton(r),
                  SizedBox(height: r.hp(4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Header con avatar ─────────────────────────────────────────────────────
  Widget _buildHeader(Responsive r) {
    return SliverAppBar(
      expandedHeight: r.hp(30),
      pinned: true,
      backgroundColor: ColorsApp.blueNavy,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: const Text('Mi perfil',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          padding: EdgeInsets.only(top: r.hp(4)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ColorsApp.blueNavy, ColorsApp.depBlue],
            ),
          ),
          child: Obx(() {
            final isAdmin = c.rol.value == 'Administrador';
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: r.hp(5)),
                // Avatar con anillo exterior
                Container(
                  width: r.ip(12),
                  height: r.ip(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4),
                        width: r.ip(0.5)),
                  ),
                  padding: EdgeInsets.all(r.ip(0.5)),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      c.initials.value,
                      style: TextStyle(
                        fontSize: r.ip(3.5),
                        fontWeight: FontWeight.w700,
                        color: ColorsApp.blueNavy,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: r.hp(1.5)),
                Text(
                  c.nombre.value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.ip(2),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.hp(0.8)),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(3.5), vertical: r.hp(0.5)),
                  decoration: BoxDecoration(
                    color: isAdmin
                        ? const Color(0xFF16A34A)
                        : Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(r.ip(2)),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4), width: 1),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: r.ip(0.65),
                      height: r.ip(0.65),
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                    ),
                    SizedBox(width: r.wp(1.5)),
                    Text(
                      c.rol.value,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: r.ip(1.3),
                          fontWeight: FontWeight.w600),
                    ),
                  ]),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // ── Sección con tarjeta ───────────────────────────────────────────────────
  Widget _section(Responsive r, String title, List<Widget> items,
      {Color accentColor = const Color(0xFF0D47A1)}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: r.wp(1), bottom: r.hp(1)),
          child: Row(children: [
            Container(
              width: r.ip(0.4),
              height: r.ip(1.6),
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(r.ip(0.3)),
              ),
            ),
            SizedBox(width: r.wp(2)),
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: r.ip(1.2),
                fontWeight: FontWeight.w700,
                color: ColorsApp.textMuted,
                letterSpacing: 0.8,
              ),
            ),
          ]),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(r.ip(1.4)),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: r.ip(1.2),
                offset: Offset(0, r.hp(0.4)),
              ),
            ],
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  // ── Tile de información (solo lectura) ────────────────────────────────────
  Widget _infoTile(
    Responsive r, {
    required IconData icon,
    required String label,
    required RxString valueObs,
    bool isLast = false,
    Color? iconBgColor,
    Color? iconColor,
  }) {
    return Obx(() => _tile(
          r,
          icon: icon,
          label: label,
          trailing: Text(
            valueObs.value,
            style: TextStyle(
                fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          ),
          isLast: isLast,
          onTap: null,
          iconBgColor: iconBgColor,
          iconColor: iconColor,
        ));
  }

  // ── Tile de acción ────────────────────────────────────────────────────────
  Widget _actionTile(
    Responsive r, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Widget? trailing,
    bool isLast = false,
    Color? iconBgColor,
    Color? iconColor,
  }) {
    return _tile(
      r,
      icon: icon,
      label: label,
      trailing: trailing ??
          Icon(Icons.chevron_right,
              color: ColorsApp.textMuted, size: r.ip(2)),
      isLast: isLast,
      onTap: onTap,
      iconBgColor: iconBgColor,
      iconColor: iconColor,
    );
  }

  Widget _tile(
    Responsive r, {
    required IconData icon,
    required String label,
    required Widget trailing,
    required bool isLast,
    VoidCallback? onTap,
    Color? iconBgColor,
    Color? iconColor,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: isLast
              ? BorderRadius.only(
                  bottomLeft: Radius.circular(r.ip(1.4)),
                  bottomRight: Radius.circular(r.ip(1.4)),
                )
              : BorderRadius.zero,
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: r.wp(4), vertical: r.hp(1.8)),
            child: Row(
              children: [
                Container(
                  width: r.ip(3.4),
                  height: r.ip(3.4),
                  decoration: BoxDecoration(
                    color: iconBgColor ?? ColorsApp.blueBg,
                    borderRadius: BorderRadius.circular(r.ip(0.8)),
                  ),
                  child: Icon(icon,
                      size: r.ip(1.8), color: iconColor ?? ColorsApp.blueNavy),
                ),
                SizedBox(width: r.wp(3.5)),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                        fontSize: r.ip(1.5),
                        fontWeight: FontWeight.w500,
                        color: ColorsApp.textDark),
                  ),
                ),
                trailing,
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
            height: 0,
            thickness: 0.5,
            indent: r.wp(4) + r.ip(3.4) + r.wp(3.5),
          ),
      ],
    );
  }

  // ── Diálogo cambiar contraseña ────────────────────────────────────────────
  void _showChangePasswordDialog(BuildContext context, Responsive r) {
    Get.dialog(
      _ChangePasswordDialog(controller: c, r: r),
      barrierDismissible: false,
    );
  }

  // ── Botón cerrar sesión ───────────────────────────────────────────────────
  Widget _logoutButton(Responsive r) {
    return SizedBox(
      width: double.infinity,
      height: r.hp(6.5),
      child: ElevatedButton.icon(
        onPressed: c.logout,
        icon: Icon(Icons.logout, size: r.ip(2), color: Colors.white),
        label: Text(
          'Cerrar sesión',
          style: TextStyle(
              fontSize: r.ip(1.7),
              fontWeight: FontWeight.w600,
              color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsApp.redDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.ip(1.4)),
          ),
        ),
      ),
    );
  }
}

// ── Diálogo cambiar contraseña (StatefulWidget para lifecycle correcto) ───────
class _ChangePasswordDialog extends StatefulWidget {
  final PerfilController controller;
  final Responsive r;

  const _ChangePasswordDialog({required this.controller, required this.r});

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  late final TextEditingController _curr;
  late final TextEditingController _new;
  late final TextEditingController _conf;

  bool _showCurr = false;
  bool _showNew  = false;
  bool _showConf = false;
  bool _saving   = false;
  String _error  = '';

  @override
  void initState() {
    super.initState();
    _curr = TextEditingController();
    _new  = TextEditingController();
    _conf = TextEditingController();
  }

  @override
  void dispose() {
    _curr.dispose();
    _new.dispose();
    _conf.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final curr = _curr.text.trim();
    final nw   = _new.text.trim();
    final conf = _conf.text.trim();

    if (curr.isEmpty || nw.isEmpty || conf.isEmpty) {
      setState(() => _error = 'Completa todos los campos.');
      return;
    }
    if (nw != conf) {
      setState(() => _error = 'Las contraseñas nuevas no coinciden.');
      return;
    }
    if (nw.length < 6) {
      setState(() => _error = 'La nueva contraseña debe tener al menos 6 caracteres.');
      return;
    }

    setState(() { _saving = true; _error = ''; });
    final err = await widget.controller.changePassword(curr, nw);

    if (!mounted) return;

    if (err == null) {
      Get.back();
      final r = widget.r;
      Get.snackbar(
        'Contraseña actualizada',
        'Tu contraseña se cambió correctamente.',
        backgroundColor: ColorsApp.greenBg,
        colorText: ColorsApp.greenDark,
        icon: Icon(Icons.check_circle_outline, color: ColorsApp.greenDark),
        snackPosition: SnackPosition.BOTTOM,
        margin: EdgeInsets.all(r.wp(4)),
        borderRadius: r.ip(1.2),
      );
    } else {
      setState(() { _saving = false; _error = err; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;

    Widget passField({
      required TextEditingController ctrl,
      required String label,
      required bool visible,
      required VoidCallback onToggle,
    }) {
      return TextField(
        controller: ctrl,
        obscureText: !visible,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: r.ip(1.35), color: ColorsApp.textMuted),
          prefixIcon: Icon(Icons.lock_outline, size: r.ip(2), color: ColorsApp.textMuted),
          suffixIcon: IconButton(
            icon: Icon(
              visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: r.ip(2),
              color: ColorsApp.textMuted,
            ),
            onPressed: onToggle,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(r.ip(1)),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(r.ip(1)),
            borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(r.ip(1)),
            borderSide: BorderSide(color: ColorsApp.blueNavy, width: 1.5),
          ),
          contentPadding: EdgeInsets.symmetric(
              horizontal: r.wp(3), vertical: r.hp(1.5)),
        ),
      );
    }

    return Dialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r.ip(2))),
      backgroundColor: Colors.white,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(r.wp(5)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: r.ip(6),
            height: r.ip(6),
            decoration: BoxDecoration(
                color: ColorsApp.blueBg, shape: BoxShape.circle),
            child: Icon(Icons.lock_reset_outlined,
                size: r.ip(3), color: ColorsApp.blueNavy),
          ),
          SizedBox(height: r.hp(1.5)),
          Text('Cambiar contraseña',
              style: TextStyle(
                  fontSize: r.ip(1.8),
                  fontWeight: FontWeight.w700,
                  color: ColorsApp.textDark)),
          SizedBox(height: r.hp(2)),
          passField(
            ctrl: _curr,
            label: 'Contraseña actual',
            visible: _showCurr,
            onToggle: () => setState(() => _showCurr = !_showCurr),
          ),
          SizedBox(height: r.hp(1.5)),
          passField(
            ctrl: _new,
            label: 'Nueva contraseña',
            visible: _showNew,
            onToggle: () => setState(() => _showNew = !_showNew),
          ),
          SizedBox(height: r.hp(1.5)),
          passField(
            ctrl: _conf,
            label: 'Confirmar nueva contraseña',
            visible: _showConf,
            onToggle: () => setState(() => _showConf = !_showConf),
          ),
          if (_error.isNotEmpty) ...[
            SizedBox(height: r.hp(1.2)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                  horizontal: r.wp(3), vertical: r.hp(1)),
              decoration: BoxDecoration(
                color: ColorsApp.redBg,
                borderRadius: BorderRadius.circular(r.ip(0.8)),
              ),
              child: Text(_error,
                  style: TextStyle(
                      fontSize: r.ip(1.3), color: ColorsApp.redDark)),
            ),
          ],
          SizedBox(height: r.hp(2.5)),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _saving ? null : () => Get.back(),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
                  side: BorderSide(color: Colors.black.withValues(alpha: 0.15)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(r.ip(1))),
                ),
                child: Text('Cancelar',
                    style: TextStyle(
                        fontSize: r.ip(1.5), color: ColorsApp.textMuted)),
              ),
            ),
            SizedBox(width: r.wp(3)),
            Expanded(
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorsApp.blueNavy,
                  disabledBackgroundColor:
                      ColorsApp.blueNavy.withValues(alpha: 0.5),
                  padding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(r.ip(1))),
                ),
                child: _saving
                    ? SizedBox(
                        width: r.ip(2),
                        height: r.ip(2),
                        child: const CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text('Guardar',
                        style: TextStyle(
                            fontSize: r.ip(1.5),
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
