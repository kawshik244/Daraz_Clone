

class UserAddress {
  final String city;
  final String street;
  final String zipcode;

  const UserAddress({
    required this.city,
    required this.street,
    required this.zipcode,
  });

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      city: json['city'] as String,
      street: json['street'] as String,
      zipcode: json['zipcode'] as String,
    );
  }
}

class UserModel {
  final int id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String phone;
  final UserAddress address;

  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.address,
  });

  String get fullName => '$firstName $lastName';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      username: json['username'] as String,
      firstName: json['name']['firstname'] as String,
      lastName: json['name']['lastname'] as String,
      phone: json['phone'] as String,
      address: UserAddress.fromJson(json['address'] as Map<String, dynamic>),
    );
  }
}
