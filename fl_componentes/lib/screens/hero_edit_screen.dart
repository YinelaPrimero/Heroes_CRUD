import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_componentes/models/models.dart';
import 'package:fl_componentes/providers/hero_form_provider.dart';
import 'package:fl_componentes/services/heroes_service.dart';
import 'package:fl_componentes/ui/input_decorations.dart';

class HeroEditScreen extends StatelessWidget {
  const HeroEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final heroesService = Provider.of<HeroesService>(context);

    return ChangeNotifierProvider(
      create: (_) => HeroFormProvider(
        heroesService.selectedHero ??
            HeroModel(
              nombre: '',
              bio: '',
              img: '',
              aparicion: DateTime.now(),
              casa: 'Marvel',
            ),
      ),
      child: const _HeroScreenBody(),
    );
  }
}

class _HeroScreenBody extends StatelessWidget {
  const _HeroScreenBody();

  @override
  Widget build(BuildContext context) {
    final heroesService = Provider.of<HeroesService>(context);
    final heroForm = Provider.of<HeroFormProvider>(context);
    final hero = heroForm.hero;
    final isEditing = hero.uid != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Héroe' : 'Nuevo Héroe'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirmar eliminación'),
                    content: Text('¿Desea eliminar a ${hero.nombre}?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );

                if (confirm == true && context.mounted) {
                  final error = await heroesService.deleteHero(hero.uid!);
                  if (context.mounted) {
                    if (error == null) {
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(error),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  offset: const Offset(0, 5),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Form(
              key: heroForm.formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  _ImageSelector(hero: hero),
                  const SizedBox(height: 20),
                  TextFormField(
                    initialValue: hero.nombre,
                    onChanged: (value) => hero.nombre = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El nombre es obligatorio';
                      }
                      if (value.length < 3) {
                        return 'El nombre debe tener al menos 3 caracteres';
                      }
                      return null;
                    },
                    decoration: InputDecorations.authInputDecoration(
                      hintText: 'Nombre del héroe',
                      labelText: 'Nombre',
                      prefixIcon: Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    initialValue: hero.bio,
                    maxLines: 3,
                    onChanged: (value) => hero.bio = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'La biografía es obligatoria';
                      }
                      if (value.length < 10) {
                        return 'La biografía debe tener al menos 10 caracteres';
                      }
                      return null;
                    },
                    decoration: InputDecorations.authInputDecoration(
                      hintText: 'Biografía del héroe',
                      labelText: 'Biografía',
                      prefixIcon: Icons.description_outlined,
                    ),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: hero.casa,
                    decoration: InputDecorations.authInputDecoration(
                      hintText: 'Casa del héroe',
                      labelText: 'Casa',
                      prefixIcon: Icons.home_outlined,
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Marvel', child: Text('Marvel')),
                      DropdownMenuItem(value: 'DC', child: Text('DC Comics')),
                      DropdownMenuItem(value: 'Otra', child: Text('Otra')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        hero.casa = value;
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  _DateSelector(hero: hero),
                  const SizedBox(height: 30),
                  MaterialButton(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    disabledColor: Colors.grey,
                    elevation: 0,
                    color: Theme.of(context).primaryColor,
                    onPressed: heroForm.isLoading
                        ? null
                        : () async {
                            FocusScope.of(context).unfocus();

                            if (!heroForm.isValidForm()) return;

                            heroForm.isLoading = true;

                            String? errorMessage;
                            if (isEditing) {
                              errorMessage = await heroesService.updateHero(hero);
                            } else {
                              errorMessage = await heroesService.createHero(hero);
                            }

                            heroForm.isLoading = false;

                            if (context.mounted) {
                              if (errorMessage == null) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isEditing
                                          ? 'Héroe actualizado exitosamente'
                                          : 'Héroe creado exitosamente',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(errorMessage),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 80, vertical: 15),
                      child: Text(
                        heroForm.isLoading
                            ? 'Guardando...'
                            : (isEditing ? 'Actualizar' : 'Crear'),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageSelector extends StatelessWidget {
  final HeroModel hero;

  const _ImageSelector({required this.hero});

  @override
  Widget build(BuildContext context) {
    final heroForm = Provider.of<HeroFormProvider>(context);

    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: hero.img.isEmpty
                ? const Icon(Icons.image_outlined, size: 100, color: Colors.grey)
                : FadeInImage(
                    placeholder: const AssetImage('assets/jar-loading.gif'),
                    image: NetworkImage(hero.img),
                    fit: BoxFit.cover,
                    imageErrorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image_outlined,
                          size: 100, color: Colors.grey);
                    },
                  ),
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          initialValue: hero.img,
          onChanged: (value) {
            hero.img = value;
            heroForm.updateUI();
          },
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'La URL de la imagen es obligatoria';
            }
            if (value.length > 255) {
              return 'La URL es demasiado larga (máx 255 caracteres). Usa una URL directa.';
            }
            if (!Uri.tryParse(value)!.isAbsolute) {
              return 'Ingrese una URL válida';
            }
            return null;
          },
          decoration: InputDecorations.authInputDecoration(
            hintText: 'https://ejemplo.com/imagen.jpg',
            labelText: 'URL de la imagen',
            prefixIcon: Icons.link,
            helperText: 'Usa URLs directas (ej: .jpg, .png). Evita URLs de búsqueda.',
            helperMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

class _DateSelector extends StatefulWidget {
  final HeroModel hero;

  const _DateSelector({required this.hero});

  @override
  State<_DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<_DateSelector> {
  late TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(
      text:
          '${widget.hero.aparicion.day}/${widget.hero.aparicion.month}/${widget.hero.aparicion.year}',
    );
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _dateController,
      readOnly: true,
      decoration: InputDecorations.authInputDecoration(
        hintText: 'Fecha de aparición',
        labelText: 'Fecha de aparición',
        prefixIcon: Icons.calendar_today_outlined,
      ),
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: widget.hero.aparicion,
          firstDate: DateTime(1900),
          lastDate: DateTime.now(),
        );
        if (picked != null && picked != widget.hero.aparicion) {
          setState(() {
            widget.hero.aparicion = picked;
            _dateController.text = '${picked.day}/${picked.month}/${picked.year}';
          });
        }
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'La fecha de aparición es obligatoria';
        }
        return null;
      },
    );
  }
}