import 'dart:convert';

class HeroModel {
  String? uid;
  String nombre;
  String bio;
  String img;
  DateTime aparicion;
  String casa;
  bool? estado;

  HeroModel({
    this.uid,
    required this.nombre,
    required this.bio,
    required this.img,
    required this.aparicion,
    required this.casa,
    this.estado,
  });

  factory HeroModel.fromJson(String str) => HeroModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory HeroModel.fromMap(Map<String, dynamic> json) => HeroModel(
        uid: json["uid"] ?? json["id"]?.toString(),
        nombre: json["nombre"] ?? '',
        bio: json["bio"] ?? '',
        img: json["img"] ?? '',
        aparicion: DateTime.parse(json["aparicion"]),
        casa: json["casa"] ?? 'Otra',
        estado: json["estado"],
      );

  Map<String, dynamic> toMap() => {
        if (uid != null) "uid": uid,
        "nombre": nombre,
        "bio": bio,
        "img": img,
        "aparicion": "${aparicion.year.toString().padLeft(4, '0')}-${aparicion.month.toString().padLeft(2, '0')}-${aparicion.day.toString().padLeft(2, '0')}",
        "casa": casa,
        if (estado != null) "estado": estado,
      };

  HeroModel copy() => HeroModel(
        uid: uid,
        nombre: nombre,
        bio: bio,
        img: img,
        aparicion: aparicion,
        casa: casa,
        estado: estado,
      );
}