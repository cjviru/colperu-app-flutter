import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'loancreatecontroller.dart';

class LoanCreateScreen extends StatelessWidget {
  LoanCreateScreen({super.key});

  final LoanCreateController c = Get.put(LoanCreateController());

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
              // Info del cliente
              _clienteBadge(r),
              SizedBox(height: r.hp(2)),

              _sectionLabel(r, 'Datos del préstamo'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _montoRow(r),
                _divider(),
                _field(r,
                  controller: c.totalCuotasCtrl,
                  label: 'Total de cuotas',
                  hint: 'Ingrese el número de cuotas',
                  icon: Icons.layers_outlined,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'El número de cuotas es requerido';
                    final n = int.tryParse(v.trim());
                    if (n == null || n <= 0) return 'Ingresa un número válido mayor a 0';
                    return null;
                  },
                ),
                _divider(),
                _montoCuotaDisplay(r),
                _divider(),
                _frecuenciaSelector(r),
              ]),

              SizedBox(height: r.hp(2)),
              _sectionLabel(r, 'Fechas'),
              SizedBox(height: r.hp(1.2)),
              _card(r, children: [
                _datePicker(r, context, label: 'Fecha de inicio',
                    icon: Icons.date_range_outlined,
                    value: c.fechaInicio,
                    onTap: () => c.pickFechaInicio(context)),
                _divider(),
                _fechaFinDisplay(r),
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
  PreferredSizeWidget _buildAppBar(Responsive r) => AppBar(
    backgroundColor: ColorsApp.blueNavy, elevation: 0,
    toolbarHeight: r.hp(7),
    leading: Obx(() => IconButton(
      icon: Icon(Icons.arrow_back_ios_new,
          color: c.isLoading.value ? Colors.white38 : Colors.white),
      onPressed: c.isLoading.value ? null : () => Get.back(),
    )),
    title: Text('Nuevo préstamo',
        style: TextStyle(color: Colors.white, fontSize: r.ip(2), fontWeight: FontWeight.w700)),
  );

  // ── Badge cliente ──────────────────────────────────────────────────────────
  Widget _clienteBadge(Responsive r) {
    return Container(
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: ColorsApp.blueBg,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: ColorsApp.blueNavy.withValues(alpha: 0.15)),
      ),
      child: Row(children: [
        Container(
          width: r.ip(4.2), height: r.ip(4.2),
          decoration: BoxDecoration(color: ColorsApp.blueNavy, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(c.cliente.initials,
              style: TextStyle(fontSize: r.ip(1.5), fontWeight: FontWeight.w700, color: Colors.white)),
        ),
        SizedBox(width: r.wp(3)),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.cliente.nombre,
              style: TextStyle(fontSize: r.ip(1.5), fontWeight: FontWeight.w600, color: ColorsApp.blueNavy)),
          Text('DNI: ${c.cliente.dni}',
              style: TextStyle(fontSize: r.ip(1.3), color: ColorsApp.blueNavyLight)),
        ]),
      ]),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Widget _sectionLabel(Responsive r, String text) => Text(text,
      style: TextStyle(fontSize: r.ip(1.4), fontWeight: FontWeight.w600,
          color: ColorsApp.textMuted, letterSpacing: 0.5));

  Widget _card(Responsive r, {required List<Widget> children}) => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(children: children));

  Widget _divider() => const Divider(height: 0, thickness: 0.5, indent: 16, endIndent: 16);

  // ── Campo de texto ─────────────────────────────────────────────────────────
  Widget _field(Responsive r, {
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    Widget? prefixIconOverride,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(0.4)),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
        decoration: InputDecoration(
          labelText: label, hintText: hint,
          prefixIcon: prefixIconOverride ?? Icon(icon, size: r.ip(2), color: ColorsApp.textMuted),
          border: InputBorder.none,
          errorStyle: TextStyle(fontSize: r.ip(1.2), color: Colors.red.shade600),
          labelStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
          hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.greyInactive),
        ),
        validator: validator,
      ),
    );
  }

  // ── Monto (input) + Total a pagar (calculado) en una fila ─────────────────
  Widget _montoRow(Responsive r) {
    return Container(
      margin: EdgeInsets.all(r.wp(3)),
      decoration: BoxDecoration(
        color: ColorsApp.blueBg,
        borderRadius: BorderRadius.circular(r.ip(1)),
        border: Border.all(color: ColorsApp.blueNavy.withValues(alpha: 0.12)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: r.wp(3)),
                child: TextFormField(
                  controller: c.montoCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
                  decoration: InputDecoration(
                    labelText: 'Monto',
                    hintText: 'Ingrese el monto',
                    prefixText: 'S/ ',
                    prefixStyle: TextStyle(
                        fontSize: r.ip(1.5),
                        fontWeight: FontWeight.w700,
                        color: ColorsApp.textMuted),
                    border: InputBorder.none,
                    errorStyle: TextStyle(fontSize: r.ip(1.2), color: Colors.red.shade600),
                    labelStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
                    hintStyle: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.greyInactive),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'El monto es requerido';
                    final n = double.tryParse(v.trim());
                    if (n == null || n <= 0) return 'Ingresa un monto válido mayor a 0';
                    return null;
                  },
                ),
              ),
            ),
            VerticalDivider(
                width: 1, thickness: 1,
                color: ColorsApp.blueNavy.withValues(alpha: 0.15)),
            Expanded(
              child: Obx(() {
                final tieneTotal = c.montoBase.value > 0;
                final total      = c.montoBase.value + c.montoInteres.value;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: r.wp(3), vertical: r.hp(1.4)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Total a pagar',
                          style: TextStyle(fontSize: r.ip(1.2), color: ColorsApp.textMuted)),
                      SizedBox(height: r.hp(0.3)),
                      Text(
                        tieneTotal ? 'S/ ${total.toStringAsFixed(2)}' : '—',
                        style: TextStyle(
                          fontSize: r.ip(1.5),
                          fontWeight: tieneTotal ? FontWeight.w700 : FontWeight.normal,
                          color: tieneTotal ? ColorsApp.blueNavy : ColorsApp.greyInactive,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ── Monto por cuota (calculado automáticamente) ───────────────────────────
  Widget _montoCuotaDisplay(Responsive r) {
    return Obx(() {
      final tiene = c.montoCuota.value > 0;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.6)),
        child: Row(children: [
          Icon(Icons.calculate_outlined, size: r.ip(2), color: ColorsApp.textMuted),
          SizedBox(width: r.wp(3)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Monto por cuota (con interés 20%)',
                  style: TextStyle(fontSize: r.ip(1.3), color: ColorsApp.textMuted)),
              SizedBox(height: r.hp(0.3)),
              Text(
                tiene
                    ? 'S/ ${c.montoCuota.value.toStringAsFixed(2)}'
                    : 'Se calculará automáticamente',
                style: TextStyle(
                  fontSize: r.ip(1.6),
                  fontWeight: tiene ? FontWeight.w600 : FontWeight.normal,
                  color: tiene ? ColorsApp.blueNavy : ColorsApp.greyInactive,
                ),
              ),
              if (tiene) ...[
                SizedBox(height: r.hp(0.4)),
                Text(
                  'Interés total: S/ ${c.montoInteres.value.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: r.ip(1.2), color: ColorsApp.textMuted),
                ),
              ],
            ]),
          ),
        ]),
      );
    });
  }

  // ── Selector de frecuencia ─────────────────────────────────────────────────
  Widget _frecuenciaSelector(Responsive r) {
    return Obx(() => Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.4)),
      child: Row(children: [
        Icon(Icons.repeat_outlined, size: r.ip(2), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(3)),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: c.frecuenciaPago.value,
              isExpanded: true,
              style: TextStyle(fontSize: r.ip(1.5), color: ColorsApp.textDark),
              items: c.frecuencias.map((f) => DropdownMenuItem(
                value: f['value'],
                child: Text(f['label']!),
              )).toList(),
              onChanged: (v) { if (v != null) c.setFrecuencia(v); },
            ),
          ),
        ),
      ]),
    ));
  }

  // ── Fecha fin (calculada automáticamente) ─────────────────────────────────
  Widget _fechaFinDisplay(Responsive r) {
    return Obx(() => Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.6)),
      child: Row(children: [
        Icon(Icons.event_outlined, size: r.ip(2), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(3)),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Fecha de fin (calculada)',
                style: TextStyle(fontSize: r.ip(1.3), color: ColorsApp.textMuted)),
            SizedBox(height: r.hp(0.3)),
            Text(
              c.fechaFin.value.isEmpty ? 'Se calculará automáticamente' : c.fechaFin.value,
              style: TextStyle(
                fontSize: r.ip(1.5),
                fontWeight: c.fechaFin.value.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
                color: c.fechaFin.value.isNotEmpty ? ColorsApp.textDark : ColorsApp.greyInactive,
              ),
            ),
          ]),
        ),
      ]),
    ));
  }

  // ── Date picker ────────────────────────────────────────────────────────────
  Widget _datePicker(Responsive r, BuildContext context, {
    required String label,
    required IconData icon,
    required RxString value,
    required VoidCallback onTap,
  }) {
    return Obx(() => InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.6)),
        child: Row(children: [
          Icon(icon, size: r.ip(2), color: ColorsApp.textMuted),
          SizedBox(width: r.wp(3)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: TextStyle(fontSize: r.ip(1.3), color: ColorsApp.textMuted)),
              SizedBox(height: r.hp(0.3)),
              Text(
                value.value.isEmpty ? 'Seleccionar fecha' : value.value,
                style: TextStyle(
                  fontSize: r.ip(1.5),
                  color: value.value.isEmpty ? ColorsApp.greyInactive : ColorsApp.textDark,
                  fontWeight: value.value.isEmpty ? FontWeight.normal : FontWeight.w500,
                ),
              ),
            ]),
          ),
          Icon(Icons.chevron_right, size: r.ip(2), color: ColorsApp.textMuted),
        ]),
      ),
    ));
  }

  // ── Botón guardar ──────────────────────────────────────────────────────────
  Widget _saveButton(Responsive r) {
    return Obx(() => SizedBox(
      width: double.infinity, height: r.hp(6.5),
      child: ElevatedButton(
        onPressed: c.isLoading.value ? null : () => c.save(),
        style: ElevatedButton.styleFrom(
          backgroundColor: ColorsApp.blueNavy, elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.ip(1.4))),
        ),
        child: c.isLoading.value
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
            : Text('Registrar préstamo',
                style: TextStyle(fontSize: r.ip(1.7), fontWeight: FontWeight.w600, color: Colors.white)),
      ),
    ));
  }
}
