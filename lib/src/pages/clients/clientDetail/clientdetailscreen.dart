import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../models/prestamo_model.dart';
import 'clientdetailcontroller.dart';

class ClientDetailScreen extends StatelessWidget {
  ClientDetailScreen({super.key});

  final ClientDetailController c = Get.put(ClientDetailController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColorsApp.blueNavy,
        onPressed: () => Get.toNamed('/clientes/prestamo/crear', arguments: c.cliente),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Obx(() {
        final scrollable = c.isLoading.value || c.prestamos.isNotEmpty;
        return CustomScrollView(
          physics: scrollable
              ? const BouncingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          slivers: [
          _buildHeader(r),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(2), r.wp(4), r.hp(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _clientInfoCard(r),
                  SizedBox(height: r.hp(2.5)),
                  _sectionLabel(r),
                  SizedBox(height: r.hp(1.2)),
                  Obx(() {
                    if (c.isLoading.value) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: r.hp(4)),
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    }
                    if (c.errorMsg.value.isNotEmpty) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: r.hp(3)),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.cloud_off_outlined,
                                size: r.ip(5), color: ColorsApp.greyInactive),
                            SizedBox(height: r.hp(1.5)),
                            Text(c.errorMsg.value,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
                            SizedBox(height: r.hp(1.5)),
                            ElevatedButton.icon(
                              onPressed: c.loadPrestamos,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reintentar'),
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorsApp.blueNavy),
                            ),
                          ]),
                        ),
                      );
                    }
                    if (c.prestamos.isEmpty) return _emptyLoans(r);
                    return Column(
                      children: c.prestamos
                          .map((p) => Padding(
                                padding: EdgeInsets.only(bottom: r.hp(1.2)),
                                child: _loanCard(r, p),
                              ))
                          .toList(),
                    );
                  }),
                ],
              ),
            ),
          ),
          ],
        );
      }),
    );
  }

  // ── SliverAppBar con stats ─────────────────────────────────────────────────
  Widget _buildHeader(Responsive r) {
    final Color colorA, colorB, avatarTextColor;
    switch (c.estadoCliente) {
      case 'expirado':
        colorA = const Color(0xFFB71C1C);
        colorB = const Color(0xFFC62828);
        avatarTextColor = const Color(0xFFB71C1C);
        break;
      case 'moroso':
        colorA = const Color(0xFFE65100);
        colorB = const Color(0xFFEF6C00);
        avatarTextColor = const Color(0xFFE65100);
        break;
      case 'al_dia':
        colorA = const Color(0xFF2E7D32);
        colorB = const Color(0xFF388E3C);
        avatarTextColor = const Color(0xFF2E7D32);
        break;
      default: // solvente
        colorA = ColorsApp.blueNavy;
        colorB = ColorsApp.blueNavyLight;
        avatarTextColor = ColorsApp.blueNavy;
    }

    return SliverAppBar(
      expandedHeight: r.hp(27),
      pinned: true,
      backgroundColor: colorA,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Get.back(),
      ),
      title: Text('Detalle del cliente',
          style: TextStyle(
              color: Colors.white,
              fontSize: r.ip(1.8),
              fontWeight: FontWeight.w600)),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colorA, colorB],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: r.hp(4)),
                // Avatar con borde blanco
                Container(
                  width: r.ip(9.5),
                  height: r.ip(9.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: r.ip(2.5),
                        offset: Offset(0, r.hp(0.5)),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    c.cliente.initials,
                    style: TextStyle(
                      fontSize: r.ip(3.2),
                      fontWeight: FontWeight.w800,
                      color: avatarTextColor,
                    ),
                  ),
                ),
                SizedBox(height: r.hp(1.2)),
                // Nombre
                Text(
                  c.cliente.nombre,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.ip(2.1),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: r.hp(1.2)),
                // Stats: préstamos + total prestado
                Obx(() {
                  final count = c.prestamos.length;
                  final total = c.prestamos
                      .where((p) => p.computedEstado != 'cancelado')
                      .fold(0.0, (sum, p) => sum + p.monto);
                  if (c.isLoading.value) {
                    return Text('Cargando...',
                        style: TextStyle(
                            color: Colors.white60,
                            fontSize: r.ip(1.3),
                            fontStyle: FontStyle.italic));
                  }
                  if (count == 0) {
                    return Text('Aún no realizó préstamos',
                        style: TextStyle(
                            color: Colors.white60,
                            fontSize: r.ip(1.3),
                            fontStyle: FontStyle.italic));
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _statPill(r,
                          Icon(Icons.receipt_long_outlined,
                              size: r.ip(1.5), color: Colors.white70),
                          '$count préstamo${count != 1 ? 's' : ''}'),
                      if (total > 0) ...[
                        SizedBox(width: r.wp(3)),
                        _statPill(r,
                            Text('S/',
                                style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: r.ip(1.3),
                                    fontWeight: FontWeight.w700)),
                            total.toStringAsFixed(2)),
                      ],
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statPill(Responsive r, Widget leading, String text) => Container(
    padding: EdgeInsets.symmetric(horizontal: r.wp(3), vertical: r.hp(0.5)),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(r.ip(2)),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      leading,
      SizedBox(width: r.wp(1.5)),
      Text(text,
          style: TextStyle(
              color: Colors.white,
              fontSize: r.ip(1.3),
              fontWeight: FontWeight.w600)),
    ]),
  );

  // ── Tarjeta info del cliente ───────────────────────────────────────────────
  Widget _clientInfoCard(Responsive r) {
    return Container(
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
      child: Column(children: [
        _infoRow(r, Icons.badge_outlined,       'DNI',       c.cliente.dni,      isFirst: true),
        _rowDivider(r),
        _infoRow(r, Icons.phone_outlined,       'Teléfono',  c.cliente.telefono),
        _rowDivider(r),
        _infoRow(r, Icons.location_on_outlined, 'Dirección', c.cliente.direccion),
        _rowDivider(r),
        _infoRow(r, Icons.person_pin_outlined,  'Cobrador',  c.cliente.cobrador),
        _rowDivider(r),
        Obx(() => _estadoRow(r)),
      ]),
    );
  }

  Widget _estadoRow(Responsive r) {
    Color bg, fg;
    switch (c.estadoCliente) {
      case 'expirado': bg = ColorsApp.redBg;    fg = ColorsApp.redDark;    break;
      case 'moroso':   bg = ColorsApp.orangeBg; fg = ColorsApp.orangeDark; break;
      case 'solvente': bg = ColorsApp.blueBg;   fg = ColorsApp.blueNavy;   break;
      default:         bg = ColorsApp.greenBg;  fg = ColorsApp.greenDark;
    }
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.1)),
      child: Row(children: [
        Container(
          width: r.ip(3.2), height: r.ip(3.2),
          decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(r.ip(0.6))),
          child: Icon(Icons.info_outline, size: r.ip(1.7), color: fg),
        ),
        SizedBox(width: r.wp(3)),
        Text('Estado  ',
            style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: r.wp(2.5), vertical: r.hp(0.4)),
          decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(r.ip(0.5))),
          child: Text(c.estadoClienteLabel,
              style: TextStyle(
                  fontSize: r.ip(1.3), fontWeight: FontWeight.w700, color: fg)),
        ),
      ]),
    );
  }

  Widget _infoRow(Responsive r, IconData icon, String label, String value,
      {bool isFirst = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.wp(4), vertical: r.hp(1.1)),
      child: Row(children: [
        Container(
          width: r.ip(3.2), height: r.ip(3.2),
          decoration: BoxDecoration(
            color: ColorsApp.blueBg,
            borderRadius: BorderRadius.circular(r.ip(0.6)),
          ),
          child: Icon(icon, size: r.ip(1.7), color: ColorsApp.blueNavy),
        ),
        SizedBox(width: r.wp(3)),
        Text('$label  ',
            style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
        Expanded(
          child: Text(value,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: r.ip(1.4),
                  fontWeight: FontWeight.w600,
                  color: ColorsApp.textDark)),
        ),
      ]),
    );
  }

  Widget _rowDivider(Responsive r) => Divider(
    height: 0, thickness: 0.5,
    indent: r.wp(4) + r.ip(3.2) + r.wp(3),
    endIndent: r.wp(4),
    color: Colors.black.withValues(alpha: 0.06),
  );

  // ── Etiqueta de sección ────────────────────────────────────────────────────
  Widget _sectionLabel(Responsive r) => Row(children: [
    Container(
      width: r.ip(3.2), height: r.ip(3.2),
      decoration: BoxDecoration(
        color: ColorsApp.blueBg,
        borderRadius: BorderRadius.circular(r.ip(0.7)),
      ),
      child: Icon(Icons.receipt_long_outlined,
          size: r.ip(1.8), color: ColorsApp.blueNavy),
    ),
    SizedBox(width: r.wp(2.5)),
    Text('Historial de préstamos',
        style: TextStyle(
            fontSize: r.ip(1.5),
            fontWeight: FontWeight.w700,
            color: ColorsApp.textDark)),
  ]);

  // ── Tarjeta de préstamo con borde de acento ────────────────────────────────
  Widget _loanCard(Responsive r, Prestamo p) {
    Color accentColor, estadoBg, estadoFg;
    switch (p.computedEstado) {
      case 'al_dia':
        accentColor = ColorsApp.greenDark;
        estadoBg    = ColorsApp.greenBg;
        estadoFg    = ColorsApp.greenDark;
        break;
      case 'vencido':
        accentColor = ColorsApp.orangeDark;
        estadoBg    = ColorsApp.orangeBg;
        estadoFg    = ColorsApp.orangeDark;
        break;
      case 'expirado':
        accentColor = ColorsApp.redDark;
        estadoBg    = ColorsApp.redBg;
        estadoFg    = ColorsApp.redDark;
        break;
      case 'cancelado':
      case 'anulado':
        accentColor = ColorsApp.purpleText;
        estadoBg    = ColorsApp.purpleBg;
        estadoFg    = ColorsApp.purpleText;
        break;
      case 'pagado':
        accentColor = ColorsApp.blueNavy;
        estadoBg    = ColorsApp.blueBg;
        estadoFg    = ColorsApp.blueNavy;
        break;
      default:
        accentColor = ColorsApp.greyInactive;
        estadoBg    = ColorsApp.bgPage;
        estadoFg    = ColorsApp.textMuted;
    }

    return GestureDetector(
      onTap: () async {
        await Get.toNamed('/clientes/prestamo', arguments: p);
        c.loadPrestamos();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(r.ip(1.4)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: r.ip(1.5),
              offset: Offset(0, r.hp(0.4)),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(r.wp(4)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Fila superior: monto + estado
                        Row(children: [
                          Container(
                            width: r.ip(4.2), height: r.ip(4.2),
                            decoration: BoxDecoration(
                              color: ColorsApp.blueBg,
                              borderRadius: BorderRadius.circular(r.ip(0.8))),
                            alignment: Alignment.center,
                            child: Text('S/',
                                style: TextStyle(
                                    fontSize: r.ip(1.7),
                                    fontWeight: FontWeight.w800,
                                    color: ColorsApp.blueNavy)),
                          ),
                          SizedBox(width: r.wp(3)),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(p.monto.toStringAsFixed(2),
                                  style: TextStyle(
                                      fontSize: r.ip(1.9),
                                      fontWeight: FontWeight.w700,
                                      color: ColorsApp.textDark)),
                              Text('${p.fechaInicio} – ${p.fechaFin}',
                                  style: TextStyle(
                                      fontSize: r.ip(1.25),
                                      color: ColorsApp.textMuted)),
                            ]),
                          ),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: r.wp(2.5), vertical: r.hp(0.4)),
                              decoration: BoxDecoration(
                                  color: estadoBg,
                                  borderRadius: BorderRadius.circular(r.ip(0.5))),
                              child: Text(p.estadoLabel,
                                  style: TextStyle(
                                      fontSize: r.ip(1.2),
                                      fontWeight: FontWeight.w700,
                                      color: estadoFg)),
                            ),
                            SizedBox(height: r.hp(0.5)),
                            Icon(Icons.chevron_right,
                                size: r.ip(2), color: ColorsApp.textMuted),
                          ]),
                        ]),
                        SizedBox(height: r.hp(1.5)),
                        Divider(height: 0, thickness: 0.5,
                            color: Colors.black.withValues(alpha: 0.06)),
                        SizedBox(height: r.hp(1)),
                        // Cuotas
                        Row(children: [
                          Icon(Icons.calendar_today_outlined,
                              size: r.ip(1.4), color: ColorsApp.textMuted),
                          SizedBox(width: r.wp(1.5)),
                          Text('${p.cuotasPagadas}/${p.totalCuotas} cuotas',
                              style: TextStyle(
                                  fontSize: r.ip(1.3),
                                  fontWeight: FontWeight.w600,
                                  color: ColorsApp.textDark)),
                          SizedBox(width: r.wp(2)),
                          Container(
                            width: 4, height: 4,
                            decoration: BoxDecoration(
                                color: ColorsApp.greyInactive,
                                shape: BoxShape.circle),
                          ),
                          SizedBox(width: r.wp(2)),
                          Text('S/ ${p.montoCuota.toStringAsFixed(2)}/${p.frecuenciaLabel.toLowerCase()}',
                              style: TextStyle(
                                  fontSize: r.ip(1.3),
                                  color: ColorsApp.textMuted)),
                        ]),
                        SizedBox(height: r.hp(0.8)),
                        // Barra de progreso
                        ClipRRect(
                          borderRadius: BorderRadius.circular(r.ip(0.5)),
                          child: LinearProgressIndicator(
                            value: p.progreso,
                            minHeight: r.hp(0.8),
                            backgroundColor: ColorsApp.bgPage,
                            valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                          ),
                        ),
                    ],
                  ),
        ),
      ),
    );
  }

  Widget _emptyLoans(Responsive r) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: r.hp(4)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: r.ip(9), height: r.ip(9),
            decoration: BoxDecoration(
              color: ColorsApp.blueBg,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.receipt_long_outlined,
                size: r.ip(4.5), color: ColorsApp.blueNavy),
          ),
          SizedBox(height: r.hp(2)),
          Text('Sin préstamos registrados',
              style: TextStyle(
                  fontSize: r.ip(1.6),
                  fontWeight: FontWeight.w700,
                  color: ColorsApp.textDark)),
          SizedBox(height: r.hp(0.5)),
          Text('Toca + para agregar el primero',
              style: TextStyle(
                  fontSize: r.ip(1.35), color: ColorsApp.textMuted)),
        ]),
      ),
    );
  }
}
