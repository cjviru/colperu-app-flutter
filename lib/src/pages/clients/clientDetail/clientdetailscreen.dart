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
      body: CustomScrollView(
        slivers: [
          _buildHeader(r),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(2), r.wp(4), r.hp(3)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _clientInfoCard(r),
                  SizedBox(height: r.hp(2.5)),
                  _sectionLabel(r, 'Historial de préstamos'),
                  SizedBox(height: r.hp(1.2)),
                  Obx(() {
                    if (c.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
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
      ),
    );
  }

  // ── SliverAppBar ───────────────────────────────────────────────────────────
  Widget _buildHeader(Responsive r) {
    return SliverAppBar(
      expandedHeight: r.hp(20),
      pinned: true,
      backgroundColor: ColorsApp.blueNavy,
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
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [ColorsApp.blueNavy, ColorsApp.depBlue],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: r.hp(9)),
              Container(
                width: r.ip(8),
                height: r.ip(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: r.ip(2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  c.cliente.initials,
                  style: TextStyle(
                    fontSize: r.ip(2.8),
                    fontWeight: FontWeight.w700,
                    color: ColorsApp.blueNavy,
                  ),
                ),
              ),
              SizedBox(height: r.hp(1)),
              Text(
                c.cliente.nombre,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: r.ip(1.9),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Tarjeta info del cliente ───────────────────────────────────────────────
  Widget _clientInfoCard(Responsive r) {
    return Container(
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(children: [
        _infoRow(r, Icons.badge_outlined,      'DNI',      c.cliente.dni),
        _divider(),
        _infoRow(r, Icons.phone_outlined,      'Teléfono', c.cliente.telefono),
        _divider(),
        _infoRow(r, Icons.location_on_outlined,'Dirección',c.cliente.direccion),
        _divider(),
        _infoRow(r, Icons.person_outline,      'Cobrador', c.cliente.cobrador),
        _divider(),
        Obx(() => _infoRowWithBadge(r)),
      ]),
    );
  }

  Widget _infoRow(Responsive r, IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.hp(1.1)),
      child: Row(children: [
        Icon(icon, size: r.ip(1.8), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(3)),
        Text('$label: ',
            style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
        Expanded(
          child: Text(value,
              textAlign: TextAlign.right,
              style: TextStyle(
                  fontSize: r.ip(1.4),
                  fontWeight: FontWeight.w500,
                  color: ColorsApp.textDark)),
        ),
      ]),
    );
  }

  Widget _infoRowWithBadge(Responsive r) {
    Color bg, fg;
    switch (c.estadoCliente) {
      case 'moroso':   bg = ColorsApp.redBg;   fg = ColorsApp.redDark;   break;
      case 'solvente': bg = ColorsApp.blueBg;  fg = ColorsApp.blueNavy;  break;
      default:         bg = ColorsApp.greenBg; fg = ColorsApp.greenDark;
    }
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.hp(1.1)),
      child: Row(children: [
        Icon(Icons.info_outline, size: r.ip(1.8), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(3)),
        Text('Estado: ',
            style: TextStyle(fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
        const Spacer(),
        Container(
          padding: EdgeInsets.symmetric(horizontal: r.wp(2.5), vertical: r.hp(0.4)),
          decoration: BoxDecoration(
              color: bg, borderRadius: BorderRadius.circular(r.ip(0.5))),
          child: Text(c.estadoClienteLabel,
              style: TextStyle(
                  fontSize: r.ip(1.3), fontWeight: FontWeight.w600, color: fg)),
        ),
      ]),
    );
  }

  Widget _divider() =>
      const Divider(height: 0, thickness: 0.5, indent: 28, endIndent: 0);

  // ── Label de sección ───────────────────────────────────────────────────────
  Widget _sectionLabel(Responsive r, String text) => Text(text,
      style: TextStyle(
          fontSize: r.ip(1.5),
          fontWeight: FontWeight.w700,
          color: ColorsApp.textDark));

  // ── Tarjeta de préstamo ────────────────────────────────────────────────────
  Widget _loanCard(Responsive r, Prestamo p) {
    Color estadoBg, estadoFg;
    switch (p.computedEstado) {
      case 'al_dia':    estadoBg = ColorsApp.greenBg;  estadoFg = ColorsApp.greenDark;  break;
      case 'vencido':   estadoBg = ColorsApp.redBg;    estadoFg = ColorsApp.redDark;    break;
      case 'cancelado': estadoBg = ColorsApp.purpleBg; estadoFg = ColorsApp.purpleText; break;
      default:          estadoBg = ColorsApp.orangeBg; estadoFg = ColorsApp.orangeDark;
    }

    return GestureDetector(
      onTap: () async {
        await Get.toNamed('/clientes/prestamo', arguments: p);
        c.loadPrestamos();
      },
      child: Container(
        padding: EdgeInsets.all(r.wp(4)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(r.ip(1.4)),
          border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Fila superior: monto + estado
          Row(children: [
            Container(
              width: r.ip(4),
              height: r.ip(4),
              decoration: BoxDecoration(
                  color: ColorsApp.blueBg,
                  borderRadius: BorderRadius.circular(r.ip(0.8))),
              child: Icon(Icons.attach_money,
                  size: r.ip(2.2), color: ColorsApp.blueNavy),
            ),
            SizedBox(width: r.wp(3)),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('S/ ${p.monto.toStringAsFixed(2)}',
                    style: TextStyle(
                        fontSize: r.ip(1.8),
                        fontWeight: FontWeight.w700,
                        color: ColorsApp.textDark)),
                Text('${p.fechaInicio} – ${p.fechaFin}',
                    style: TextStyle(
                        fontSize: r.ip(1.25), color: ColorsApp.textMuted)),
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
                        fontWeight: FontWeight.w600,
                        color: estadoFg)),
              ),
              SizedBox(height: r.hp(0.4)),
              Icon(Icons.chevron_right,
                  size: r.ip(2), color: ColorsApp.textMuted),
            ]),
          ]),

          SizedBox(height: r.hp(1.5)),
          const Divider(height: 0, thickness: 0.5),
          SizedBox(height: r.hp(1.2)),

          // Barra de progreso cuotas
          Row(children: [
            Text('Cuotas: ',
                style: TextStyle(
                    fontSize: r.ip(1.3), color: ColorsApp.textMuted)),
            Text('${p.cuotasPagadas}/${p.totalCuotas}',
                style: TextStyle(
                    fontSize: r.ip(1.3),
                    fontWeight: FontWeight.w600,
                    color: ColorsApp.textDark)),
            SizedBox(width: r.wp(2)),
            Text('· S/ ${p.montoCuota.toStringAsFixed(2)}/${p.frecuenciaLabel.toLowerCase()}',
                style: TextStyle(
                    fontSize: r.ip(1.3), color: ColorsApp.textMuted)),
          ]),
          SizedBox(height: r.hp(0.8)),
          ClipRRect(
            borderRadius: BorderRadius.circular(r.ip(0.5)),
            child: LinearProgressIndicator(
              value: p.progreso,
              minHeight: r.hp(0.7),
              backgroundColor: ColorsApp.bgPage,
              valueColor: AlwaysStoppedAnimation<Color>(
                p.computedEstado == 'vencido' ? ColorsApp.redDark : ColorsApp.blueNavy,
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _emptyLoans(Responsive r) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: r.hp(4)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.receipt_long_outlined,
              size: r.ip(5.5), color: ColorsApp.greyInactive),
          SizedBox(height: r.hp(1.5)),
          Text('Sin préstamos registrados',
              style: TextStyle(
                  fontSize: r.ip(1.6),
                  fontWeight: FontWeight.w600,
                  color: ColorsApp.textMuted)),
        ]),
      ),
    );
  }
}
