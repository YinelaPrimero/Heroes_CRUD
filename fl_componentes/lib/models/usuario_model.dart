import 'dart:convert';

class UsuarioModel {
  String? uid;
  String nombre;
  String correo;
  String? password;
  String? img;
  String? rol;
  bool? estado;
  bool? google;

  UsuarioModel({
    this.uid,
    required this.nombre,
    required this.correo,
    this.password,
    this.img,
    this.rol,
    this.estado,
    this.google,
  });

  factory UsuarioModel.fromJson(String str) => UsuarioModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UsuarioModel.fromMap(Map<String, dynamic> json) => UsuarioModel(
        uid: json["uid"] ?? json["id"]?.toString(),
        nombre: json["nombre"],
        correo: json["correo"],
        password: json["password"],
        img: json["img"],
        rol: json["rol"],
        estado: json["estado"],
        google: json["google"],
      );

  bool get isAdmin => rol == 'ADMIN_ROLE';

  bool get isUser => rol == 'USER_ROLE';

  Map<String, dynamic> toMap() => {
        if (uid != null) "uid": uid,
        "nombre": nombre,
        "correo": correo,
        if (password != null) "password": password,
        if (img != null) "img": img,
        if (rol != null) "rol": rol,
        if (estado != null) "estado": estado,
        if (google != null) "google": google,
      };
}