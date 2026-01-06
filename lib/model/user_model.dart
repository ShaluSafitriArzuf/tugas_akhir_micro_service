class User {
  final String name;
  final String email;
  final String? password; // Password opsional, hanya dipakai saat register

  User({required this.name, required this.email, this.password});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(name: json['name'], email: json['email']);
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email, 'password': password};
  }
}