import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_componentes/services/heroes_service.dart';
import 'package:fl_componentes/services/auth_service.dart';

class HeroesListScreen extends StatelessWidget {
  const HeroesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final heroesService = Provider.of<HeroesService>(context);
    final authService = Provider.of<AuthService>(context, listen: false);

    final currentUser = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Lista de Héroes'),
            if (currentUser != null)
              Text(
                '${currentUser.nombre} (${currentUser.rol ?? 'USER'})',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await authService.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, 'login');
              }
            },
          ),
        ],
      ),
      body: heroesService.isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : heroesService.heroes.isEmpty
              ? const Center(
                  child: Text(
                    'No hay héroes disponibles',
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    await heroesService.loadHeroes();
                  },
                  child: ListView.builder(
                    itemCount: heroesService.heroes.length,
                    itemBuilder: (context, index) {
                      final hero = heroesService.heroes[index];
                      return Dismissible(
                        key: Key(hero.uid ?? index.toString()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20.0),
                          color: Colors.red,
                          child: const Icon(
                            Icons.delete_forever,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        confirmDismiss: (direction) async {
                          return await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Confirmar'),
                                content: Text(
                                    '¿Estás seguro de eliminar a ${hero.nombre}?'),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancelar'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Eliminar',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        onDismissed: (direction) async {
                          if (hero.uid != null) {
                            final error = await heroesService.deleteHero(hero.uid!);
                            if (context.mounted) {
                              if (error != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(error),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Héroe eliminado exitosamente'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        child: Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          child: ListTile(
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundImage: NetworkImage(hero.img),
                              onBackgroundImageError: (_, __) {},
                              child: hero.img.isEmpty
                                  ? Text(hero.nombre[0].toUpperCase())
                                  : null,
                            ),
                            title: Text(
                              hero.nombre,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(hero.bio,
                                    maxLines: 2, overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.home,
                                        size: 16, color: Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Text(hero.casa,
                                        style: TextStyle(
                                            fontSize: 12, color: Colors.grey[600])),
                                    const SizedBox(width: 10),
                                    Icon(Icons.calendar_today,
                                        size: 16, color: Colors.grey[600]),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${hero.aparicion.day}/${hero.aparicion.month}/${hero.aparicion.year}',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: Icon(Icons.arrow_forward_ios,
                                color: Colors.grey[400]),
                            onTap: () {
                              heroesService.selectHero(hero);
                              Navigator.pushNamed(context, 'hero_edit');
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          heroesService.clearSelectedHero();
          Navigator.pushNamed(context, 'hero_edit');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}