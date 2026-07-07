import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../models/prestamo_model.dart';
import '../../../controllers/session_controller.dart';
import 'loandetailcontroller.dart';

class LoanDetailScreen extends StatelessWidget {
  LoanDetailScreen({super.key});

  final LoanDetailController c = Get.put(LoanDetailController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(r),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.wp(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _summaryCard(r),
            SizedBox(height: r.hp(2)),
            _progressCard(r),
            SizedBox(height: r.hp(2.5)),
            _sectionLabel(r, 'Detalle de cuotas'),
            SizedBox(height: r.hp(1.2)),
            _cuotasTable(r),
            SizedBox(height: r.hp(3)),
          ],
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(Responsive r) {
    return PreferredSize(
      preferredSize: Size.fromHeight(r.hp(7)),
      child: Obx(() {
        Color headerColor;
        switch (c.estadoPrestamo) {
          case 'vencido':   headerColor = const Color(0xFFE65100); break;
          case 'expirado':  headerColor = const Color(0xFFB71C1C); break;
          case 'anulado':   headerColor = const Color(0xFF6A1B9A); break;
          case 'cancelado': headerColor = ColorsApp.purpleText;    break;
          case 'pagado':    headerColor = const Color(0xFF1B5E20); break;
          case 'al_dia':    headerColor = const Color(0xFF2E7D32); break;
          default:          headerColor = ColorsApp.blueNavy;
        }
        final isAdmin   = Get.find<SessionController>().isAdmin;
        final cancelado = c.estadoPrestamo == 'cancelado' ||
                          c.estadoPrestamo == 'pagado'    ||
                          c.estadoPrestamo == 'anulado';
        return AppBar(
          backgroundColor: headerColor, elevation: 0,
          toolbarHeight: r.hp(7),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text('Préstamo ${c.prestamo.id}',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: r.ip(1.8),
                  fontWeight: FontWeight.w600)),
          actions: [
            Container(
              margin: EdgeInsets.only(right: r.wp(2)),
              padding: EdgeInsets.symmetric(
                  horizontal: r.wp(2.5), vertical: r.hp(0.4)),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(r.ip(1)),
              ),
              child: Text(c.estadoPrestamoLabel,
                  style: TextStyle(color: Colors.white, fontSize: r.ip(1.3))),
            ),
            if (isAdmin && !cancelado)
              IconButton(
                icon: const Icon(Icons.block, color: Colors.white),
                tooltip: 'Cancelar préstamo',
                onPressed: () => _showCancelarDialog(r),
              ),
          ],
        );
      }),
    );
  }

  // ── Tarjeta resumen ────────────────────────────────────────────────────────
  Widget _summaryCard(Responsive r) {
    return Container(
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(children: [
        _summaryRow(r, Icons.attach_money,                    'Capital prestado',  'S/ ${c.prestamo.monto.toStringAsFixed(2)}'),
        _divider(),
        _summaryRow(r, Icons.percent,                         'Interés (20%)',     'S/ ${c.prestamo.montoInteres.toStringAsFixed(2)}'),
        _divider(),
        _summaryRow(r, Icons.account_balance_wallet_outlined, 'Total a pagar',     'S/ ${(c.prestamo.monto + c.prestamo.montoInteres).toStringAsFixed(2)}'),
        _divider(),
        _summaryRow(r, Icons.calendar_month,                  'Monto por cuota',  'S/ ${c.prestamo.montoCuota.toStringAsFixed(2)}'),
        _divider(),
        _summaryRow(r, Icons.repeat_outlined,                 'Frecuencia',        c.prestamo.frecuenciaLabel),
        _divider(),
        _summaryRow(r, Icons.date_range_outlined,  'Inicio',         c.prestamo.fechaInicio),
        _divider(),
        _summaryRow(r, Icons.event_outlined,       'Vencimiento',    c.prestamo.fechaFin),
        _divider(),
        _summaryRow(r, Icons.layers_outlined,      'Total cuotas',   '${c.prestamo.totalCuotas}'),
      ]),
    );
  }

  Widget _summaryRow(Responsive r, IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.hp(1.1)),
      child: Row(children: [
        Icon(icon, size: r.ip(1.8), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(3)),
        Expanded(child: Text(label,
            style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted))),
        Text(value, style: TextStyle(
            fontSize: r.ip(1.4),
            fontWeight: FontWeight.w600,
            color: ColorsApp.textDark)),
      ]),
    );
  }

  Widget _divider() =>
      const Divider(height: 0, thickness: 0.5, indent: 28, endIndent: 0);

  // ── Tarjeta de progreso ────────────────────────────────────────────────────
  Widget _progressCard(Responsive r) {
    final p = c.prestamo;
    return Container(
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Obx(() => Row(children: [
          Text('Progreso del préstamo',
              style: TextStyle(
                  fontSize: r.ip(1.5),
                  fontWeight: FontWeight.w600,
                  color: ColorsApp.textDark)),
          const Spacer(),
          Text(
            '${(c.progresoActual * 100).toStringAsFixed(0)}%',
            style: TextStyle(
                fontSize: r.ip(1.5),
                fontWeight: FontWeight.w700,
                color: c.estadoPrestamo == 'expirado'
                    ? ColorsApp.redDark
                    : c.estadoPrestamo == 'vencido'
                    ? ColorsApp.orangeDark
                    : ColorsApp.blueNavy),
          ),
        ])),
        SizedBox(height: r.hp(1.2)),
        Obx(() => ClipRRect(
          borderRadius: BorderRadius.circular(r.ip(0.5)),
          child: LinearProgressIndicator(
            value: c.progresoActual,
            minHeight: r.hp(1.2),
            backgroundColor: ColorsApp.bgPage,
            valueColor: AlwaysStoppedAnimation<Color>(
              c.estadoPrestamo == 'expirado'
                  ? ColorsApp.redDark
                  : c.estadoPrestamo == 'vencido'
                  ? ColorsApp.orangeDark
                  : ColorsApp.blueNavy,
            ),
          ),
        )),
        SizedBox(height: r.hp(1.5)),
        Obx(() => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _statChip(r, '${c.cuotasPagadasCount}', 'Pagadas',
                ColorsApp.greenBg, ColorsApp.greenDark),
            _statChip(r, '${c.cuotasPendientesCount}', 'Pendientes',
                ColorsApp.orangeBg, ColorsApp.orangeDark),
            _statChip(r, '${p.totalCuotas}', 'Total',
                ColorsApp.blueBg, ColorsApp.blueNavy),
          ],
        )),
      ]),
    );
  }

  Widget _statChip(
      Responsive r, String value, String label, Color bg, Color fg) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: r.wp(1)),
        padding: EdgeInsets.symmetric(vertical: r.hp(1)),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(r.ip(1))),
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  fontSize: r.ip(1.8),
                  fontWeight: FontWeight.w700,
                  color: fg)),
          Text(label,
              style: TextStyle(fontSize: r.ip(1.2), color: fg)),
        ]),
      ),
    );
  }

  // ── Label de sección ───────────────────────────────────────────────────────
  Widget _sectionLabel(Responsive r, String text) => Text(text,
      style: TextStyle(
          fontSize: r.ip(1.5),
          fontWeight: FontWeight.w700,
          color: ColorsApp.textDark));

  // ── Tabla de cuotas ────────────────────────────────────────────────────────
  Widget _cuotasTable(Responsive r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          // Encabezado
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: r.wp(4), vertical: r.hp(1.2)),
            decoration: BoxDecoration(
              color: ColorsApp.bgPage,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(r.ip(1.4)),
                topRight: Radius.circular(r.ip(1.4)),
              ),
            ),
            child: Row(children: [
              SizedBox(width: r.wp(8),
                  child: Text('N°', style: _headerStyle(r))),
                  SizedBox(width: r.wp(3)),
              Expanded(child: Text('Vencimiento', style: _headerStyle(r))),
              Expanded(child: Text('Pago',        style: _headerStyle(r))),
              SizedBox(width: r.wp(20),
                  child: Text('Estado',
                      textAlign: TextAlign.right, style: _headerStyle(r))),
            ]),
          ),
          const Divider(height: 0, thickness: 0.5),
          // Filas
          Obx(() {
            if (c.isLoading.value) {
              return Padding(
                padding: EdgeInsets.all(r.wp(6)),
                child: const Center(child: CircularProgressIndicator()),
              );
            }
            if (c.errorMsg.value.isNotEmpty) {
              return Padding(
                padding: EdgeInsets.all(r.wp(4)),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.cloud_off_outlined,
                      size: r.ip(4), color: ColorsApp.greyInactive),
                  SizedBox(height: r.hp(1)),
                  Text(c.errorMsg.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                  SizedBox(height: r.hp(1.5)),
                  ElevatedButton.icon(
                    onPressed: c.loadCuotas,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                    style: ElevatedButton.styleFrom(backgroundColor: ColorsApp.blueNavy),
                  ),
                ]),
              );
            }
            if (c.cuotas.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(r.wp(6)),
                child: Center(
                  child: Text('Sin cuotas registradas',
                      style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                ),
              );
            }
            return Column(
              children: List.generate(c.cuotas.length, (i) {
                final cuota = c.cuotas[i];
                final isLast = i == c.cuotas.length - 1;
                return _cuotaRow(r, cuota, isLast, i);
              }),
            );
          }),
        ],
      ),
    );
  }

  TextStyle _headerStyle(Responsive r) => TextStyle(
      fontSize: r.ip(1.25),
      fontWeight: FontWeight.w600,
      color: ColorsApp.textMuted);

  Widget _cuotaRow(Responsive r, Cuota cuota, bool isLast, int index) {
    Color estadoBg, estadoFg;
    IconData estadoIcon;
    String estadoLabel;
    switch (cuota.estado) {
      case 'pagada':
        estadoBg   = ColorsApp.greenBg;
        estadoFg   = ColorsApp.greenDark;
        estadoIcon = Icons.check_circle_outline;
        estadoLabel = 'Pagada';
        break;
      case 'vencida':
        estadoBg   = ColorsApp.orangeBg;
        estadoFg   = ColorsApp.orangeDark;
        estadoIcon = Icons.cancel_outlined;
        estadoLabel = 'Vencida';
        break;
      case 'cancelado':
        estadoBg   = ColorsApp.bgPage;
        estadoFg   = ColorsApp.textMuted;
        estadoIcon = Icons.block_outlined;
        estadoLabel = 'Cancelado';
        break;
      default:
        estadoBg   = ColorsApp.blueBg;
        estadoFg   = ColorsApp.blueNavyLight;
        estadoIcon = Icons.schedule_outlined;
        estadoLabel = 'Pendiente';
    }

    final isPagable = cuota.estado != 'pagada' &&
        c.estadoPrestamo != 'cancelado' &&
        c.estadoPrestamo != 'pagado' &&
        c.estadoPrestamo != 'anulado';

    return Column(children: [
      InkWell(
        onTap: isPagable
            ? () => _showPagarSheet(r, cuota, index)
            : null,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: r.wp(4), vertical: r.hp(1.3)),
          child: Row(children: [
            // N° cuota
            SizedBox(
              width: r.wp(8),
              child: Container(
                width: r.ip(2.8),
                height: r.ip(2.8),
                decoration: BoxDecoration(
                    color: ColorsApp.bgPage, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text('${cuota.numero}',
                    style: TextStyle(
                        fontSize: r.ip(1.25),
                        fontWeight: FontWeight.w600,
                        color: ColorsApp.textDark)),
              ),
            ),

            SizedBox(width: r.wp(3)),
            // Fecha vencimiento
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(cuota.fechaVencimiento,
                    style: TextStyle(
                        fontSize: r.ip(1.3), color: ColorsApp.textDark)),
                Text('S/ ${cuota.monto.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: r.ip(1.2), color: ColorsApp.textMuted)),
              ]),
            ),
            // Fecha pago
            Expanded(
              child: Text(
                cuota.fechaPago ?? '—',
                style: TextStyle(
                    fontSize: r.ip(1.3),
                    color: cuota.fechaPago != null
                        ? ColorsApp.greenDark
                        : ColorsApp.textMuted),
              ),
            ),
            // Estado badge
            SizedBox(
              width: r.wp(23),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(1.8), vertical: r.hp(0.4)),
                  decoration: BoxDecoration(
                      color: estadoBg,
                      borderRadius: BorderRadius.circular(r.ip(0.5))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(estadoIcon, size: r.ip(1.3), color: estadoFg),
                    SizedBox(width: r.wp(0.8)),
                    Text(estadoLabel,
                        style: TextStyle(
                            fontSize: r.ip(1.1),
                            fontWeight: FontWeight.w600,
                            color: estadoFg)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
      if (!isLast) const Divider(height: 0, thickness: 0.5),
    ]);
  }

  void _showPagarSheet(Responsive r, Cuota cuota, int index) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.fromLTRB(r.wp(6), r.hp(2.5), r.wp(6), r.hp(4)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(r.ip(2))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: r.wp(12),
              height: r.hp(0.5),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(r.ip(1)),
              ),
            ),
            SizedBox(height: r.hp(2.5)),
            Container(
              padding: EdgeInsets.all(r.ip(1.5)),
              decoration: BoxDecoration(
                color: ColorsApp.greenBg,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.payments_outlined,
                  size: r.ip(3.2), color: ColorsApp.greenDark),
            ),
            SizedBox(height: r.hp(1.5)),
            Text('Registrar pago',
                style: TextStyle(
                    fontSize: r.ip(1.8),
                    fontWeight: FontWeight.w700,
                    color: ColorsApp.textDark)),
            SizedBox(height: r.hp(0.8)),
            Text(
              'Cuota N° ${cuota.numero}  ·  S/ ${cuota.monto.toStringAsFixed(2)}',
              style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted),
            ),
            SizedBox(height: r.hp(0.4)),
            Text(
              'Vence: ${cuota.fechaVencimiento}',
              style: TextStyle(fontSize: r.ip(1.3), color: ColorsApp.textMuted),
            ),
            SizedBox(height: r.hp(3)),
            Obx(() => c.isLoading.value
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: r.hp(1)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: r.ip(2.2), height: r.ip(2.2),
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: ColorsApp.blueNavy),
                      ),
                      SizedBox(width: r.wp(3)),
                      Text('Registrando pago...',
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
                  SizedBox(width: r.wp(4)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await c.pagarCuota(index);
                        if (c.errorMsg.value.isEmpty) {
                          Get.back();
                          Get.snackbar(
                            'Pago registrado',
                            'Cuota N° ${cuota.numero} pagada correctamente',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: const Color(0xFF3B6D11),
                            colorText: Colors.white,
                            duration: const Duration(seconds: 3),
                            icon: const Icon(Icons.check_circle_outline,
                                color: Colors.white),
                          );
                        } else {
                          Get.snackbar('Error', c.errorMsg.value,
                              snackPosition: SnackPosition.BOTTOM);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsApp.blueNavy,
                        padding: EdgeInsets.symmetric(vertical: r.hp(1.5)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(r.ip(1))),
                      ),
                      child: Text('Confirmar pago',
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
      isScrollControlled: true,
    );
  }

  void _showCancelarDialog(Responsive r) {
    final pendiente = c.montoPendiente;
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.ip(1.8))),
        contentPadding: EdgeInsets.fromLTRB(
            r.wp(6), r.hp(2.5), r.wp(6), r.hp(1)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: EdgeInsets.all(r.ip(1.5)),
            decoration: BoxDecoration(
              color: ColorsApp.redBg, shape: BoxShape.circle),
            child: Icon(Icons.block,
                size: r.ip(3.2), color: ColorsApp.redDark),
          ),
          SizedBox(height: r.hp(1.5)),
          Text('¿Cancelar préstamo?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: r.ip(1.8),
                  fontWeight: FontWeight.w700,
                  color: ColorsApp.textDark)),
          SizedBox(height: r.hp(1.5)),
          Container(
            padding: EdgeInsets.all(r.wp(4)),
            decoration: BoxDecoration(
              color: ColorsApp.bgPage,
              borderRadius: BorderRadius.circular(r.ip(1)),
            ),
            child: Column(children: [
              _dialogInfoRow(r, 'Monto total',
                  'S/ ${c.prestamo.monto.toStringAsFixed(2)}'),
              SizedBox(height: r.hp(0.8)),
              _dialogInfoRow(r, 'Pendiente por pagar',
                  'S/ ${pendiente.toStringAsFixed(2)}',
                  valueColor: ColorsApp.redDark),
            ]),
          ),
          SizedBox(height: r.hp(1.2)),
          Text('Esta acción no se puede deshacer.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: r.ip(1.25), color: ColorsApp.textMuted)),
          SizedBox(height: r.hp(2)),
          Obx(() => c.isLoading.value
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: r.hp(1)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: r.ip(2), height: r.ip(2),
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: ColorsApp.redDark),
                      ),
                      SizedBox(width: r.wp(3)),
                      Text('Cancelando...',
                          style: TextStyle(
                              fontSize: r.ip(1.4),
                              color: ColorsApp.textMuted)),
                    ],
                  ),
                )
              : Row(children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                        side: BorderSide(color: ColorsApp.greyInactive),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(r.ip(1))),
                      ),
                      child: Text('Volver',
                          style: TextStyle(
                              fontSize: r.ip(1.4),
                              color: ColorsApp.textMuted)),
                    ),
                  ),
                  SizedBox(width: r.wp(3)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: c.cancelarPrestamo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsApp.redDark,
                        padding: EdgeInsets.symmetric(vertical: r.hp(1.4)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(r.ip(1))),
                      ),
                      child: Text('Sí, cancelar',
                          style: TextStyle(
                              fontSize: r.ip(1.4),
                              fontWeight: FontWeight.w700,
                              color: Colors.white)),
                    ),
                  ),
                ])),
        ]),
      ),
      barrierDismissible: false,
    );
  }

  Widget _dialogInfoRow(Responsive r, String label, String value,
      {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: r.ip(1.3), color: ColorsApp.textMuted)),
        Text(value,
            style: TextStyle(
                fontSize: r.ip(1.4),
                fontWeight: FontWeight.w700,
                color: valueColor ?? ColorsApp.textDark)),
      ],
    );
  }
}
