import 'package:colperu/src/pages/Home/Home_screen.dart';
import 'package:colperu/src/pages/cobrador/cobrador_home_screen.dart';
import 'package:colperu/src/pages/splash/splash.dart';
import 'package:colperu/src/pages/Login/loginscreen.dart';
import 'package:colperu/src/pages/perfil/perfilscreen.dart';
import 'package:colperu/src/pages/clients/clientscreen.dart';
import 'package:colperu/src/pages/employees/employeeReadDeelete/employeereaddeletescreen.dart';
import 'package:colperu/src/pages/employees/employeeCreate/employeecreatescreen.dart';
import 'package:colperu/src/pages/employees/employeeEdit/employeeeditscreenn.dart';
import 'package:colperu/src/pages/clients/clientCreate/clientcreatescreen.dart';
import 'package:colperu/src/pages/clients/clientEdit/clienteditscreen.dart';
import 'package:colperu/src/pages/clients/clientDetail/clientdetailscreen.dart';
import 'package:colperu/src/pages/clients/loanDetail/loandetailscreen.dart';
import 'package:colperu/src/pages/clients/loanCreate/loancreatescreen.dart';
import 'package:colperu/src/pages/routes/routesList/routeslistscreen.dart';
import 'package:colperu/src/pages/routes/routeCreate/routecreatescreen.dart';
import 'package:colperu/src/pages/routes/routeEdit/routeeditscreen.dart';
import 'package:get/get.dart';

final appRoutes = [
  GetPage(name: '/splash',           page: () => const SplashScrenn()),
  GetPage(name: '/',                 page: () => LoginScreen()),
  GetPage(name: '/inicio',           page: () => HomeScreen()),
  GetPage(name: '/cobrador/inicio',  page: () => CobradorHomeScreen()),
  GetPage(name: '/perfil',           page: () => PerfilScreen()),
  GetPage(name: '/clientes',         page: () => ClientScreen()),
  GetPage(name: '/clientes/crear',   page: () => ClientCreateScreen()),
  GetPage(name: '/clientes/editar',  page: () => ClientEditScreen()),
  GetPage(name: '/clientes/detalle', page: () => ClientDetailScreen()),
  GetPage(name: '/clientes/prestamo',       page: () => LoanDetailScreen()),
  GetPage(name: '/clientes/prestamo/crear', page: () => LoanCreateScreen()),
  GetPage(name: '/personal',         page: () => EmployeeReadDeleteScreen()),
  GetPage(name: '/personal/crear',   page: () => EmployeeCreateScreen()),
  GetPage(name: '/personal/editar',  page: () => EmployeeEditScreen()),
  GetPage(name: '/rutas',            page: () => RoutesListScreen()),
  GetPage(name: '/rutas/crear',      page: () => RouteCreateScreen()),
  GetPage(name: '/rutas/editar',     page: () => RouteEditScreen()),
];
