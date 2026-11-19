
class UserModel {
  final String uid;
  final String nombres;
  final String apellidoPaterno;
  final String apellidoMaterno;
  final String curp;
  final String correo;
  final DateTime fechaRegistro;

  UserModel({
    required this.uid,
    required this.nombres,
    required this.apellidoPaterno,
    required this.apellidoMaterno,
    required this.curp,
    required this.correo,
    required this.fechaRegistro,
  });

  // Convierte el objeto en un mapa para Firestore.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'nombres': nombres,
      'apellidoPaterno': apellidoPaterno,
      'apellidoMaterno': apellidoMaterno,
      'curp': curp,
      'correo': correo,
      'fechaRegistro': fechaRegistro,
    };
  }
}
