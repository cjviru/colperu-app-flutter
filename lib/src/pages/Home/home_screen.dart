import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';
import 'home_controller.dart';
import '../../controllers/session_controller.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final HomeController c = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: _buildAppBar(context, r),
      drawer: _buildDrawer(r),
      onDrawerChanged: (isOpened) { if (isOpened) c.syncIndexWithRoute(); },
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
            'Dashboard',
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
            decoration: BoxDecoration(color: ColorsApp.blueNavy, shape: BoxShape.circle),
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
          // ── Cabecera ──────────────────────────────────────────────────────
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
                    child: Image.asset(
                      'assets/img/logoSF.png',
                      width: r.wp(40),
                      height: r.ip(10),
                      fit: BoxFit.contain,
                    ),
                  ),
                  
                  SizedBox(height: r.hp(0.4)),
                  Obx(() {
                    final session = Get.find<SessionController>();
                    return Column(
                      children: [
                        Text(
                          session.isAdmin ? 'Administrador' : 'Cobrador',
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
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),

          // ── Menú ──────────────────────────────────────────────────────────
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: r.wp(2), vertical: r.hp(1.2)),
              child: Obx(() => Column(
                    children: List.generate(
                      c.menuItems.length,
                      (i) => _menuTile(
                        r: r,
                        index: i,
                        icon: _menuIcon(i),
                        label: c.menuItems[i]['label']!,
                        selected: c.selectedIndex.value == i,
                      ),
                    ),
                  )),
            ),
          ),

          // ── Cerrar sesión ─────────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                    color: Colors.black.withValues(alpha: 0.07), width: 1),
              ),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(
                  horizontal: r.wp(3), vertical: r.hp(0.5)),
              leading: Container(
                width: r.ip(3.4),
                height: r.ip(3.4),
                decoration: BoxDecoration(
                  color: ColorsApp.redBg,
                  borderRadius: BorderRadius.circular(r.ip(0.8)),
                ),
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

  Widget _menuTile({
    required Responsive r,
    required int index,
    required IconData icon,
    required String label,
    required bool selected,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(r.ip(1)),
        onTap: () => c.selectMenu(index),
        child: Container(
          margin: EdgeInsets.only(bottom: r.hp(0.3)),
          padding: EdgeInsets.symmetric(
              horizontal: r.wp(2.5), vertical: r.hp(1.2)),
          decoration: BoxDecoration(
            color: selected ? ColorsApp.blueBg : Colors.transparent,
            borderRadius: BorderRadius.circular(r.ip(1)),
          ),
          child: Row(
            children: [
              Icon(icon,
                  size: r.ip(1.9),
                  color: selected ? ColorsApp.blueNavy : ColorsApp.textMuted),
              SizedBox(width: r.wp(2.5)),
              Text(label,
                  style: TextStyle(
                    fontSize: r.ip(1.5),
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.normal,
                    color: selected ? ColorsApp.blueNavy : ColorsApp.textMuted,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  IconData _menuIcon(int index) {
    final label = c.menuItems[index]['label'];
    switch (label) {
      case 'Dashboard': return Icons.home_outlined;
      case 'Clientes':  return Icons.person_outline;
      case 'Rutas':     return Icons.alt_route;
      case 'Personal':  return Icons.group_outlined;
      case 'Reportes':  return Icons.bar_chart_outlined;
      default:          return Icons.circle_outlined;
    }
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
          physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
          padding: EdgeInsets.all(r.wp(4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heroHeader(r),
              SizedBox(height: r.hp(1.8)),
              _kpiGrid(r),
              SizedBox(height: r.hp(1.8)),
              _cobrosTable(r),
              SizedBox(height: r.hp(1.5)),
              _personalCard(r),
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
      padding: EdgeInsets.fromLTRB(r.wp(5), r.hp(1.5), r.wp(5), r.hp(1.5)),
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
        return Column(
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
                fontSize: r.ip(2.6),
                fontWeight: FontWeight.w700,
                fontFamily: 'TitilliumWeb',
              ),
            ),
          ],
        );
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
          label: 'Total prestado',
          value: c.totalPrestado.value,
          badge: 'Cartera Activa',
          badgeBg: ColorsApp.greenBg,   badgeColor: ColorsApp.greenDark,
          iconBg: ColorsApp.blueBg,     iconColor: ColorsApp.blueNavyLight,
          icon: Icons.attach_money,
          iconAsset: 'assets/img/iconos/sol-peruano.png',
          iconTint: ColorsApp.greenDark,
        ),
        _kpiCard(r,
          label: 'Total clientes',
          value: c.totalClientes.value,
          badge: 'Clientes Registrados',
          badgeBg: ColorsApp.purpleBg,  badgeColor: ColorsApp.purpleText,
          iconBg: ColorsApp.purpleBg,   iconColor: ColorsApp.purpleText,
          icon: Icons.people_outline,
          iconAsset: 'assets/img/iconos/totalclientes.png',
          iconTint: ColorsApp.purpleText,
        ),
        _kpiCard(r,
          label: 'Préstamos vencidos',
          value: c.vencidos.value,
          badge: 'Plazo Vencido',
          badgeBg: ColorsApp.orangeBg,  badgeColor: ColorsApp.orange,
          iconBg: ColorsApp.orangeBg,   iconColor: ColorsApp.orange,
          icon: Icons.warning_amber_outlined,
          iconAsset: 'assets/img/iconos/vencidos.png',
        ),
        _kpiCard(r,
          label: 'Clientes con cuotas vencidas',
          value: c.clientesMorosos.value,
          badge: 'Al menos 1 cuota vencida',
          badgeBg: ColorsApp.redBg,     badgeColor: ColorsApp.redDark,
          iconBg: ColorsApp.redBg,      iconColor: ColorsApp.redDark,
          icon: Icons.person_off_outlined,
          iconAsset: 'assets/img/iconos/morosos.png',
        ),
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
    Color? iconTint,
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
                          fontSize: r.ip(1.2),
                          color: ColorsApp.textMuted)),
                ),
                Container(
                  width: r.ip(3.2),
                  height: r.ip(3.2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(r.ip(0.7))),
                  child: iconAsset != null
                      ? Image.asset(iconAsset, width: r.ip(2), height: r.ip(2),
                          color: iconTint, colorBlendMode: iconTint != null ? BlendMode.srcIn : null)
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

  // ── Tabla Últimos cobros ──────────────────────────────────────────────────
  Widget _cobrosTable(Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: r.ip(2),
                    decoration: BoxDecoration(
                      color: ColorsApp.blueNavy,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(width: r.wp(2)),
                  Text('Últimos préstamos',
                      style: TextStyle(
                          fontSize: r.ip(1.6), fontWeight: FontWeight.w600)),
                ],
              ),
              GestureDetector(
                onTap: () => Get.toNamed('/clientes'),
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(2), vertical: r.hp(0.4)),
                  decoration: BoxDecoration(
                    color: ColorsApp.blueBg,
                    borderRadius: BorderRadius.circular(r.ip(0.5)),
                  ),
                  child: Text('Ver todos',
                      style: TextStyle(
                          fontSize: r.ip(1.2), color: ColorsApp.blueNavyLight)),
                ),
              ),
            ],
          ),
          SizedBox(height: r.hp(1.5)),
          Row(children: [
            Expanded(flex: 3, child: _th(r, 'Cliente')),
            Expanded(flex: 2, child: _th(r, 'Cobrador')),
            Expanded(flex: 2, child: _th(r, 'Monto',  right: true)),
            Expanded(flex: 2, child: _th(r, 'Estado', right: true)),
          ]),
          Divider(height: r.hp(2), thickness: 0.5),
          Obx(() => Column(
            children: c.ultimosCobros
                .map((row) => _cobroRow(r, row))
                .toList(),
          )),
        ],
      ),
    );
  }

  Widget _th(Responsive r, String text, {bool right = false}) => Text(
        text,
        textAlign: right ? TextAlign.right : TextAlign.left,
        style: TextStyle(
            fontSize: r.ip(1.2), color: ColorsApp.textMuted),
      );

  Widget _cobroRow(Responsive r, Map<String, String> row) {
    final estado = row['estado']!;
    Color bg, fg;
    switch (estado) {
      case 'Al día':    bg = ColorsApp.greenBg;  fg = ColorsApp.greenDark;  break;
      case 'Vencido':   bg = ColorsApp.orangeBg; fg = ColorsApp.orangeDark; break;
      case 'Pagado':    bg = ColorsApp.blueBg;   fg = ColorsApp.blueNavy;   break;
      case 'Anulado':
      case 'Cancelado': bg = ColorsApp.purpleBg; fg = ColorsApp.purpleText; break;
      default:          bg = ColorsApp.redBg;    fg = ColorsApp.redDark;    // Expirado
    }
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: r.hp(1)),
          child: Row(children: [
            Expanded(flex: 3,
              child: Text(row['cliente']!,
                  style: TextStyle(
                      fontSize: r.ip(1.3), fontWeight: FontWeight.w500))),
            Expanded(flex: 2,
              child: Text(row['cobrador']!,
                  style: TextStyle(
                      fontSize: r.ip(1.3), color: ColorsApp.textMuted))),
            Expanded(flex: 2,
              child: Text(row['monto']!,
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: r.ip(1.3)))),
            Expanded(flex: 2,
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.wp(1.8), vertical: r.hp(0.3)),
                  decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(r.ip(0.5))),
                  child: Text(estado,
                      style: TextStyle(fontSize: r.ip(1.1), color: fg)),
                ),
              )),
          ]),
        ),
        const Divider(height: 0, thickness: 0.5),
      ],
    );
  }

  // ── Personal activo ───────────────────────────────────────────────────────
  Widget _personalCard(Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: r.ip(2),
                decoration: BoxDecoration(
                  color: ColorsApp.blueNavy,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(width: r.wp(2)),
              Text('Personal activo:',
                  style: TextStyle(
                      fontSize: r.ip(1.6), fontWeight: FontWeight.w600)),
            ],
          ),
          SizedBox(height: r.hp(1.8)),
          Obx(() => Column(
            children: c.personalActivo
                .map((p) => _personalTile(r, p))
                .toList(),
          )),
        ],
      ),
    );
  }

  Widget _personalTile(Responsive r, Map<String, dynamic> p) {
    final bool activo = p['activo'] as bool;
    return Padding(
      padding: EdgeInsets.only(bottom: r.hp(1.3)),
      child: Row(children: [
        Container(
          width: r.ip(4.2),
          height: r.ip(4.2),
          decoration: BoxDecoration(
              color: ColorsApp.blueBg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(p['initials'],
              style: TextStyle(
                  fontSize: r.ip(1.3),
                  fontWeight: FontWeight.w600,
                  color: ColorsApp.blueDark)),
        ),
        SizedBox(width: r.wp(2.5)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p['nombre'],
                  style: TextStyle(
                      fontSize: r.ip(1.4), fontWeight: FontWeight.w500)),
              Text(p['detalle'],
                  style: TextStyle(
                      fontSize: r.ip(1.2),
                      color: ColorsApp.textMuted)),
            ],
          ),
        ),
        Container(
          width: r.ip(1.1),
          height: r.ip(1.1),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: activo ? ColorsApp.greenActive : ColorsApp.greyInactive,
          ),
        ),
      ]),
    );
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
