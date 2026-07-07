import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import '../../controllers/session_controller.dart';
import 'cobrador_home_controller.dart';

class CobradorHomeScreen extends StatelessWidget {
  CobradorHomeScreen({super.key});

  final CobradorHomeController c = Get.put(CobradorHomeController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(context, r),
      drawer: _buildDrawer(r),
      body: _buildBody(r),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(BuildContext context, Responsive r) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      shadowColor: Colors.black12,
      toolbarHeight: r.hp(7),
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: Icon(Icons.menu, color: ColorsApp.textDark, size: r.ip(2.4)),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mi Dashboard',
            style: TextStyle(
              fontSize: r.ip(1.7),
              fontWeight: FontWeight.w600,
              color: ColorsApp.textDark,
            ),
          ),
          Text(
            _formattedDate(),
            style: TextStyle(fontSize: r.ip(1.2), color: ColorsApp.textMuted),
          ),
        ],
      ),
      actions: [
        GestureDetector(
          onTap: () => Get.toNamed('/perfil'),
          child: Container(
            margin: EdgeInsets.only(right: r.wp(3)),
            width: r.ip(3.8),
            height: r.ip(3.8),
            decoration: BoxDecoration(
                color: ColorsApp.blueNavy, shape: BoxShape.circle),
            child: Icon(Icons.person, size: r.ip(1.9), color: Colors.white),
          ),
        ),
      ],
    );
  }

  // ── Drawer ────────────────────────────────────────────────────────────────
  Widget _buildDrawer(Responsive r) {
    return Drawer(
      width: r.wp(62),
      backgroundColor: Colors.white,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(r.wp(4), r.hp(2.5), r.wp(4), r.hp(2)),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(
                      color: Colors.black.withValues(alpha: 0.07), width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(r.ip(1)),
                    child: Image.asset('assets/img/logoSF.png',
                        width: r.wp(40), height: r.ip(10), fit: BoxFit.contain),
                  ),
                  SizedBox(height: r.hp(0.4)),
                  Obx(() {
                    final session = Get.find<SessionController>();
                    return Column(children: [
                      Text(
                        'Cobrador',
                        style: TextStyle(
                          fontSize: r.ip(2),
                          color: ColorsApp.textMuted,
                          fontFamily: 'TitilliumWeb',
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: r.hp(0.3)),
                      Text(
                        session.nombre,
                        style: TextStyle(
                          fontSize: r.ip(1.5),
                          color: ColorsApp.textDark,
                          fontFamily: 'TitilliumWeb',
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ]);
                  }),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: r.wp(2), vertical: r.hp(1.2)),
              child: Column(children: [
                _drawerTile(r,
                    icon: Icons.home_outlined,
                    label: 'Inicio',
                    selected: true,
                    onTap: () => Get.back()),
                _drawerTile(r,
                    icon: Icons.person_outline,
                    label: 'Clientes',
                    selected: false,
                    onTap: () {
                      Get.back();
                      Get.toNamed('/clientes');
                    }),
                _drawerTile(r,
                    icon: Icons.account_circle_outlined,
                    label: 'Mi perfil',
                    selected: false,
                    onTap: () {
                      Get.back();
                      Get.toNamed('/perfil');
                    }),
              ]),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(
                  top: BorderSide(
                      color: Colors.black.withValues(alpha: 0.07), width: 1)),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(
                  horizontal: r.wp(3), vertical: r.hp(0.5)),
              leading: Container(
                width: r.ip(3.4),
                height: r.ip(3.4),
                decoration: BoxDecoration(
                    color: ColorsApp.redBg,
                    borderRadius: BorderRadius.circular(r.ip(0.8))),
                child: Icon(Icons.logout,
                    color: ColorsApp.redDark, size: r.ip(1.8)),
              ),
              title: Text('Cerrar sesión',
                  style: TextStyle(
                      color: ColorsApp.redDark,
                      fontSize: r.ip(1.4),
                      fontWeight: FontWeight.w500)),
              onTap: c.logout,
            ),
          ),
          SizedBox(height: r.hp(1)),
        ],
      ),
    );
  }

  Widget _drawerTile(
    Responsive r, {
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(r.ip(1)),
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(bottom: r.hp(0.3)),
          padding: EdgeInsets.symmetric(
              horizontal: r.wp(2.5), vertical: r.hp(1.2)),
          decoration: BoxDecoration(
            color: selected ? ColorsApp.blueBg : Colors.transparent,
            borderRadius: BorderRadius.circular(r.ip(1)),
          ),
          child: Row(children: [
            Icon(icon,
                size: r.ip(1.9),
                color: selected ? ColorsApp.blueNavy : ColorsApp.textMuted),
            SizedBox(width: r.wp(2.5)),
            Text(label,
                style: TextStyle(
                  fontSize: r.ip(1.5),
                  fontWeight:
                      selected ? FontWeight.w600 : FontWeight.normal,
                  color:
                      selected ? ColorsApp.blueNavy : ColorsApp.textMuted,
                )),
          ]),
        ),
      ),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody(Responsive r) {
    return Obx(() {
      if (c.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (c.errorMsg.value.isNotEmpty) {
        return Center(
          child: Padding(
            padding: EdgeInsets.all(r.wp(8)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.cloud_off_outlined,
                  size: r.ip(5.5), color: ColorsApp.greyInactive),
              SizedBox(height: r.hp(1.5)),
              Text(c.errorMsg.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: r.ip(1.4), color: ColorsApp.textMuted)),
              SizedBox(height: r.hp(2)),
              ElevatedButton.icon(
                onPressed: c.loadDashboard,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsApp.blueNavy),
              ),
            ]),
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: c.loadDashboard,
        color: ColorsApp.blueNavy,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics()),
          padding: EdgeInsets.all(r.wp(4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heroHeader(r),
              SizedBox(height: r.hp(1.8)),
              _kpiGrid(r),
              SizedBox(height: r.hp(1.8)),
              _cobrosDeHoy(r),
              SizedBox(height: r.hp(2)),
            ],
          ),
        ),
      );
    });
  }

  // ── Hero header ───────────────────────────────────────────────────────────
  Widget _heroHeader(Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(r.wp(5), r.hp(2), r.wp(5), r.hp(2)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(r.ip(1.8)),
      ),
      child: Obx(() {
        final session = Get.find<SessionController>();
        return Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bienvenido,',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: r.ip(1.5),
                    fontFamily: 'TitilliumWeb',
                  ),
                ),
                SizedBox(height: r.hp(0.3)),
                Text(
                  session.nombre,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.ip(2.4),
                    fontWeight: FontWeight.w700,
                    fontFamily: 'TitilliumWeb',
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: r.ip(7),
            height: r.ip(7),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.15),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Icon(Icons.monetization_on_outlined,
                color: Colors.white, size: r.ip(3.2)),
          ),
        ]);
      }),
    );
  }

  // ── KPIs ──────────────────────────────────────────────────────────────────
  Widget _kpiGrid(Responsive r) {
    return Obx(() => GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: r.wp(2.5),
          mainAxisSpacing: r.wp(2.5),
          childAspectRatio: 1.55,
          children: [
            _kpiCard(r,
                label: 'Mis clientes',
                value: c.totalClientes.value,
                badge: 'Total Clientes',
                badgeBg: ColorsApp.purpleBg,
                badgeColor: ColorsApp.purpleText,
                iconBg: ColorsApp.purpleBg,
                iconColor: ColorsApp.purpleText,
                iconAsset: 'assets/img/iconos/totalclientes.png',
                icon: Icons.people_outline),
            _kpiCard(r,
                label: 'Prestamos al día',
                value: c.alDia.value,
                badge: 'Sin atrasos',
                badgeBg: ColorsApp.greenBg,
                badgeColor: ColorsApp.greenDark,
                iconBg: ColorsApp.greenBg,
                iconColor: ColorsApp.greenDark,
                icon: Icons.check_circle_outline),
            _kpiCard(r,
                label: 'Prestamos con cuotas vencidas',
                value: c.clientesMorosos.value,
                badge: 'Cuotas vencidas',
                badgeBg: ColorsApp.orangeBg,
                badgeColor: ColorsApp.orangeDark,
                iconBg: ColorsApp.orangeBg,
                iconColor: ColorsApp.orangeDark,
                iconAsset: 'assets/img/iconos/morosos.png',
                icon: Icons.warning_amber_outlined),
            _kpiCard(r,
                label: 'Préstamos vencidos',
                value: c.vencidos.value,
                badge: 'Plazo vencido',
                badgeBg: ColorsApp.redBg,
                badgeColor: ColorsApp.redDark,
                iconBg: ColorsApp.redBg,
                iconColor: ColorsApp.redDark,
                iconAsset: 'assets/img/iconos/vencidos.png',
                icon: Icons.cancel_outlined),
          ],
        ));
  }

  Widget _kpiCard(
    Responsive r, {
    required String label,
    required String value,
    required String badge,
    required Color badgeBg,
    required Color badgeColor,
    required Color iconBg,
    required Color iconColor,
    required IconData icon,
    String? iconAsset,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.09),
            blurRadius: r.ip(1.8),
            offset: Offset(0, r.hp(0.6)),
          ),
        ],
      ),
      child: Container(
        margin: EdgeInsets.only(left: r.wp(1.2)),
        padding: EdgeInsets.all(r.wp(3.5)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(r.ip(1.4)),
            bottomRight: Radius.circular(r.ip(1.4)),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(label,
                      style: TextStyle(
                          fontSize: r.ip(1.2), color: ColorsApp.textMuted)),
                ),
                Container(
                  width: r.ip(3.2),
                  height: r.ip(3.2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(r.ip(0.7))),
                  child: iconAsset != null
                      ? Image.asset(iconAsset,
                          width: r.ip(2), height: r.ip(2))
                      : Icon(icon, size: r.ip(1.7), color: iconColor),
                ),
              ],
            ),
            const Spacer(),
            Text(value,
                style: TextStyle(
                    fontSize: r.ip(2),
                    fontWeight: FontWeight.w600,
                    color: ColorsApp.textDark)),
            SizedBox(height: r.hp(0.5)),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: r.wp(1.5), vertical: r.hp(0.3)),
              decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(r.ip(0.5))),
              child: Text(badge,
                  style: TextStyle(fontSize: r.ip(1.1), color: badgeColor)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Cobros de hoy ─────────────────────────────────────────────────────────
  Widget _cobrosDeHoy(Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: r.ip(1.2),
            offset: Offset(0, r.hp(0.4)),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 3,
              height: r.ip(2),
              decoration: BoxDecoration(
                color: const Color(0xFFEA580C),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(width: r.wp(2)),
            Text(
              'Cobros de hoy',
              style: TextStyle(
                fontSize: r.ip(1.6),
                fontWeight: FontWeight.w600,
                color: ColorsApp.textDark,
              ),
            ),
            const Spacer(),
            Obx(() => Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(2.5), vertical: r.hp(0.4)),
                  decoration: BoxDecoration(
                    color: ColorsApp.orangeBg,
                    borderRadius: BorderRadius.circular(r.ip(0.5)),
                  ),
                  child: Text(
                    '${c.cobrosHoy.length}',
                    style: TextStyle(
                      fontSize: r.ip(1.2),
                      color: ColorsApp.orangeDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )),
          ]),
          SizedBox(height: r.hp(1.5)),
          // Encabezado de tabla
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: r.wp(2), vertical: r.hp(0.8)),
            decoration: BoxDecoration(
              color: ColorsApp.bgPage,
              borderRadius: BorderRadius.circular(r.ip(0.6)),
            ),
            child: Row(children: [
              Expanded(
                flex: 4,
                child: Text(
                  'Cliente',
                  style: TextStyle(
                    fontSize: r.ip(1.2),
                    color: ColorsApp.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(
                width: r.wp(18),
                child: Text(
                  'Cuota',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.ip(1.2),
                    color: ColorsApp.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(
                width: r.wp(22),
                child: Text(
                  'Monto',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: r.ip(1.2),
                    color: ColorsApp.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ]),
          ),
          SizedBox(height: r.hp(0.5)),
          Obx(() => c.cobrosHoy.isEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: r.hp(3)),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_outline,
                            size: r.ip(4.5), color: ColorsApp.greenDark),
                        SizedBox(height: r.hp(0.8)),
                        Text(
                          'Sin cobros pendientes hoy',
                          style: TextStyle(
                            fontSize: r.ip(1.4),
                            color: ColorsApp.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: c.cobrosHoy
                      .map((item) => _cobrosRow(r, item))
                      .toList(),
                )),
        ],
      ),
    );
  }

  Widget _cobrosRow(Responsive r, CobrosHoyItem item) {
    final p     = item.prestamo;
    final cuota = item.cuota;

    return Column(children: [
      Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(r.ip(0.8)),
          onTap: () => Get.toNamed('/clientes/prestamo', arguments: p),
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: r.wp(2), vertical: r.hp(1.1)),
            child: Row(children: [
              Expanded(
                flex: 4,
                child: Text(
                  item.clienteNombre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: r.ip(1.4),
                    fontWeight: FontWeight.w500,
                    color: ColorsApp.textDark,
                  ),
                ),
              ),
              SizedBox(
                width: r.wp(18),
                child: Text(
                  '${cuota.numero}/${p.totalCuotas}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: r.ip(1.3),
                    color: ColorsApp.textMuted,
                  ),
                ),
              ),
              SizedBox(
                width: r.wp(22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'S/ ${cuota.monto.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: r.ip(1.3),
                        fontWeight: FontWeight.w600,
                        color: ColorsApp.blueNavy,
                      ),
                    ),
                    SizedBox(width: r.wp(1)),
                    Icon(Icons.chevron_right,
                        size: r.ip(1.8), color: ColorsApp.textMuted),
                  ],
                ),
              ),
            ]),
          ),
        ),
      ),
      const Divider(height: 0, thickness: 0.5),
    ]);
  }

  // ── Helper fecha ──────────────────────────────────────────────────────────
  String _formattedDate() {
    const days = [
      'lunes', 'martes', 'miércoles', 'jueves',
      'viernes', 'sábado', 'domingo'
    ];
    const months = [
      '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} de ${months[now.month]} ${now.year}';
  }
}
