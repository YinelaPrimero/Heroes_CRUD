//import 'package:fl_componentes/models/menu_option.dart';
import 'package:flutter/material.dart';
import 'package:fl_componentes/screens/screens.dart';
import 'package:fl_componentes/models/models.dart';
import 'package:fl_componentes/services/auth_service.dart';
import 'package:provider/provider.dart';

class AppRoutes {
  //Se puede acceder sin necesidad de instanciar la clase
  static const initialRoute = 'splash';

  // Rutas públicas que no requieren autenticación
  static final List<String> publicRoutes = ['splash', 'login', 'usuario'];

  // Rutas protegidas que requieren autenticación
  static final List<String> protectedRoutes = [
    'home',
    'heroes',
    'hero_edit',
    'listview1',
    'listview2',
    'alert',
    'card',
    'prueba',
  ];

  static final menuOptions = <MenuOption>[
//    MenuOption(route: 'home', name: 'Home',screen: const HomeScreen(),icon: Icons.home, status:0),

    MenuOption(route: 'listview1', name: 'List View Tipo 1',screen: const Listview1Screen(),icon: Icons.list, ),
    MenuOption(route: 'listview2', name: 'List View Tipo 2',screen: const Listview2Screen(),icon: Icons.list_alt_outlined, ),
    MenuOption(route: 'alert', name: 'Alerta',screen: const AlertScreen(),icon: Icons.align_vertical_bottom, ),
    MenuOption(route: 'card', name: 'Tarjetas',screen: const CardScreen(),icon: Icons.credit_card,  ),
    MenuOption(route: 'prueba', name: 'Prueba',screen: const PruebaScreen(),icon: Icons.access_alarm, ),
    //MenuOption(route: 'login', name: 'Login',screen: const LoginScreen(),icon: Icons.login, ),
    //MenuOption(route: 'usuario', name: 'Usuario',screen: const UsuarioScreen(),icon: Icons.person, ),
  ];


  static Map<String, Widget Function(BuildContext)> getAppRoutes(){

    Map<String, Widget Function(BuildContext)> appRoutes = {};


    //Adicionar de forma manual las rutas que no se quieren ver en el menu
    appRoutes.addAll({ 'splash' : ( BuildContext context ) => const SplashScreen() });
    appRoutes.addAll({ 'home' : ( BuildContext context ) => const HomeScreen() });
    appRoutes.addAll({ 'login' : ( BuildContext context ) => const LoginScreen() });
    appRoutes.addAll({ 'usuario' : ( BuildContext context ) => const UsuarioScreen() });
    appRoutes.addAll({ 'heroes' : ( BuildContext context ) => const HeroesListScreen() });
    appRoutes.addAll({ 'hero_edit' : ( BuildContext context ) => const HeroEditScreen() });

    for (final option in menuOptions){
      appRoutes.addAll({option.route: (BuildContext context) => option.screen});

    }

    return appRoutes;
  }

  /* 
  static Map<String, Widget Function(BuildContext)> routes = {
    'home': (BuildContext context) => const HomeScreen(),
    'alert': (BuildContext context) => const AlertScreen(),
    'card': (BuildContext context) => const CardScreen(),
    'listview1': (BuildContext context) => const Listview1Screen(),
    'listview2': (BuildContext context) => const Listview2Screen(),
  };
  */

  //static Route<dynamic>? Function(RouteSettings)? onGenerateRoute

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) {
        final authService = Provider.of<AuthService>(context, listen: false);
        final routeName = settings.name ?? '';

        // Si es una ruta protegida, verificar autenticación
        if (protectedRoutes.contains(routeName)) {
          return FutureBuilder<bool>(
            future: authService.isLoggedIn(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (snapshot.hasData && snapshot.data == true) {
                // Usuario autenticado, permitir acceso
                final routes = getAppRoutes();
                if (routes.containsKey(routeName)) {
                  return routes[routeName]!(context);
                }
              }

              // No autenticado o ruta no encontrada, redirigir a login
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.pushReplacementNamed(context, 'login');
              });
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            },
          );
        }

        // Ruta no encontrada
        return const Scaffold(
          body: Center(
            child: Text('Ruta no encontrada'),
          ),
        );
      },
    );
  }
}
