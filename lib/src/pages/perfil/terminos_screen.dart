import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:colperu/src/utils/responsive.dart';
import 'package:colperu/src/config/themes/colors.dart';

class TerminosScreen extends StatelessWidget {
  const TerminosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    return Scaffold(
      backgroundColor: ColorsApp.bgPage,
      appBar: AppBar(
        backgroundColor: ColorsApp.blueNavy,
        elevation: 0,
        toolbarHeight: r.hp(7),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Términos y condiciones',
          style: TextStyle(
            color: Colors.white,
            fontSize: r.ip(1.9),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.wp(5)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: r.hp(1)),
            _header(r),
            SizedBox(height: r.hp(2.5)),
            _section(r, '1. Propósito del sistema',
                'ColPeru es una plataforma de gestión interna de cobranzas y préstamos, '
                'diseñada para uso exclusivo del personal autorizado de la empresa. '
                'Su finalidad es facilitar el registro, seguimiento y control de clientes, '
                'préstamos y cobranzas de manera segura y eficiente.'),
            _section(r, '2. Acceso y credenciales',
                'El acceso al sistema está restringido al personal debidamente autorizado. '
                'Cada usuario es responsable de mantener la confidencialidad de sus credenciales '
                'de acceso (usuario y contraseña). Está estrictamente prohibido compartir, '
                'transferir o ceder las credenciales a terceros.'),
            _section(r, '3. Uso de la información',
                'La información registrada en el sistema —incluyendo datos de clientes, '
                'montos de préstamos, historial de pagos y datos del personal— es de '
                'carácter confidencial y de uso exclusivo para las operaciones internas '
                'de la empresa. Queda prohibida su divulgación, reproducción o uso fuera '
                'del contexto laboral autorizado.'),
            _section(r, '4. Privacidad de datos personales',
                'Los datos personales de los clientes son tratados en conformidad con la '
                'Ley N° 29733, Ley de Protección de Datos Personales del Perú, y su '
                'reglamento aprobado por Decreto Supremo N° 003-2013-JUS. El sistema '
                'almacena únicamente la información estrictamente necesaria para la gestión '
                'de cobranzas y no la comparte con terceros ajenos a la empresa.'),
            _section(r, '5. Responsabilidades del usuario',
                '• Registrar información veraz, completa y actualizada en el sistema.\n'
                '• No realizar operaciones fraudulentas, incorrectas o sin autorización.\n'
                '• Reportar de inmediato al administrador cualquier acceso no autorizado '
                'o incidente de seguridad detectado.\n'
                '• Cerrar sesión al terminar de usar el sistema en dispositivos compartidos.\n'
                '• Usar el sistema únicamente para los fines para los que fue habilitado.'),
            _section(r, '6. Disponibilidad del servicio',
                'El servicio puede estar sujeto a mantenimientos programados o '
                'interrupciones imprevistas por causas técnicas o de conectividad. '
                'La empresa realizará los mejores esfuerzos para garantizar la '
                'disponibilidad del sistema, pero no garantiza un funcionamiento '
                'ininterrumpido en todo momento.'),
            _section(r, '7. Propiedad intelectual',
                'El software, el diseño, la estructura y los contenidos del sistema '
                'ColPeru son propiedad intelectual de la empresa. Queda prohibida '
                'su copia, modificación, distribución o ingeniería inversa sin '
                'autorización expresa y por escrito.'),
            _section(r, '8. Modificaciones',
                'Estos términos y condiciones pueden ser actualizados en cualquier '
                'momento por la administración de la empresa. Las modificaciones '
                'serán notificadas a los usuarios a través de la aplicación y '
                'entrarán en vigencia desde su publicación.'),
            _section(r, '9. Vigencia',
                'Estos términos y condiciones entran en vigencia desde el momento '
                'en que el usuario accede al sistema por primera vez y se renuevan '
                'con cada inicio de sesión. El uso continuado del sistema implica '
                'la aceptación de los términos vigentes.',
                isLast: true),
            SizedBox(height: r.hp(3)),
            _footer(r),
            SizedBox(height: r.hp(3)),
          ],
        ),
      ),
    );
  }

  Widget _header(Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(r.wp(5)),
      decoration: BoxDecoration(
        color: ColorsApp.blueBg,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: ColorsApp.blueNavyLight.withValues(alpha: 0.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.description_outlined,
              color: ColorsApp.blueNavy, size: r.ip(2.2)),
          SizedBox(width: r.wp(2)),
          Text(
            'Términos y Condiciones de Uso',
            style: TextStyle(
              fontSize: r.ip(1.6),
              fontWeight: FontWeight.w700,
              color: ColorsApp.blueNavy,
            ),
          ),
        ]),
        SizedBox(height: r.hp(0.8)),
        Text(
          'Versión 1.0  •  Junio 2026',
          style: TextStyle(fontSize: r.ip(1.25), color: ColorsApp.textMuted),
        ),
        SizedBox(height: r.hp(0.5)),
        Text(
          'Lea detenidamente estos términos antes de usar el sistema. '
          'El acceso y uso de ColPeru implica la aceptación de las '
          'condiciones descritas a continuación.',
          style: TextStyle(
            fontSize: r.ip(1.3),
            color: ColorsApp.textMuted,
            height: 1.5,
          ),
        ),
      ]),
    );
  }

  Widget _section(Responsive r, String title, String body,
      {bool isLast = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        title,
        style: TextStyle(
          fontSize: r.ip(1.5),
          fontWeight: FontWeight.w700,
          color: ColorsApp.textDark,
        ),
      ),
      SizedBox(height: r.hp(0.8)),
      Text(
        body,
        style: TextStyle(
          fontSize: r.ip(1.35),
          color: ColorsApp.textMuted,
          height: 1.6,
        ),
      ),
      SizedBox(height: isLast ? 0 : r.hp(2.5)),
      if (!isLast)
        Divider(color: Colors.black.withValues(alpha: 0.06), thickness: 1),
      if (!isLast) SizedBox(height: r.hp(2)),
    ]);
  }

  Widget _footer(Responsive r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(r.wp(4)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(r.ip(1.4)),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Row(children: [
        Icon(Icons.info_outline, size: r.ip(1.8), color: ColorsApp.textMuted),
        SizedBox(width: r.wp(2.5)),
        Expanded(
          child: Text(
            'Para consultas sobre el uso del sistema o la privacidad de datos, '
            'comuníquese con el administrador de su empresa.',
            style: TextStyle(
              fontSize: r.ip(1.25),
              color: ColorsApp.textMuted,
              height: 1.5,
            ),
          ),
        ),
      ]),
    );
  }
}
