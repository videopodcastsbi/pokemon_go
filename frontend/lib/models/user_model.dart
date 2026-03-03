class UserModel {
  final int id;
  final String username;
  final int saldoUang;
  final String? token;

  UserModel({
    required this.id,
    required this.username,
    required this.saldoUang,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      saldoUang: json['saldo_uang'] ?? 0,
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'saldo_uang': saldoUang,
      'token': token,
    };
  }
}
