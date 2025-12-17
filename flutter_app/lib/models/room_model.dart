class RoomModel {
  final int id;
  final String roomNumber;
  final int capacity;
  final String roomType;
  final String? building;

  RoomModel({
    required this.id,
    required this.roomNumber,
    required this.capacity,
    required this.roomType,
    this.building,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'],
      roomNumber: json['room_number'] ?? json['number'],
      capacity: json['capacity'] ?? 0,
      roomType: json['room_type'] ?? json['type'] ?? 'Classroom',
      building: json['building'],
    );
  }
}