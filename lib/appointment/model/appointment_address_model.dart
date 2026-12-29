class AddressModel {
  final String id; // Unique ID for this address
  final String label; // "Home", "Grandma", "Office"
  final String fullAddress; // "123 Anna Salai, Chennai..."
  final double lat;
  final double lng;
  final String patientName; // Optional: Who lives here?
  final bool isHomeAddress;

  AddressModel({
    required this.id,
    required this.label,
    required this.fullAddress,
    required this.lat,
    required this.lng,
    this.patientName = "Self",
    required this.isHomeAddress,
  });

  // Factory to convert from Firebase Map
  factory AddressModel.fromMap(Map<String, dynamic> map, String docId) {
    return AddressModel(
      id: docId,
      label: map['label'] ?? '',
      fullAddress: map['fullAddress'] ?? '',
      lat: map['lat'] ?? 0.0,
      lng: map['lng'] ?? 0.0,
      patientName: map['patientName'] ?? 'Self',
      isHomeAddress: map['isHomeAddress'] ?? false,
    );
  }
}
