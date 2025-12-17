class SwapRequestModel {
  final int id;
  final int requesterId;
  final String requesterName;
  final int fromTimetableId;
  final String requestedDay;
  final int requestedTimeSlotId;
  final String? message;
  final String status;
  final String? reviewNotes;
  final String createdAt;

  SwapRequestModel({
    required this.id,
    required this.requesterId,
    required this.requesterName,
    required this.fromTimetableId,
    required this.requestedDay,
    required this.requestedTimeSlotId,
    this.message,
    required this.status,
    this.reviewNotes,
    required this.createdAt,
  });

  factory SwapRequestModel.fromJson(Map<String, dynamic> json) {
    return SwapRequestModel(
      id: json['id'],
      requesterId: json['requester_id'],
      requesterName: json['requester_name'] ?? '',
      fromTimetableId: json['from_timetable_id'],
      requestedDay: json['requested_day'],
      requestedTimeSlotId: json['requested_time_slot_id'],
      message: json['message'],
      status: json['status'],
      reviewNotes: json['review_notes'],
      createdAt: json['created_at'],
    );
  }
}
