class TicketModel {
  final int id;
  final String? ticketCode;
  final String title;
  final String description;
  final String status;
  final String? scannedLocation;
  final String priority;
  final String? attachmentUrl;
  final String? remarks;
  final String createdAt;

  final String empName;
  final String? empPhone;
  final String? floorNumber;
  final String? cabinNumber;
  final String? empImage;

  final String? categoryName;
  final String? subcategoryName;
  final String? subcategoryInfo;

  final String? workerName;

  final String? image;
  final String? video;
  final String? audio;

  final int? rating;
  final String? feedback;

  TicketModel({
    required this.id,
    this.ticketCode,
    required this.title,
    required this.description,
    required this.status,
    this.scannedLocation,
    required this.priority,
    this.attachmentUrl,
    this.remarks,
    required this.createdAt,
    required this.empName,
    this.empPhone,
    this.floorNumber,
    this.cabinNumber,
    this.empImage,
    this.categoryName,
    this.subcategoryName,
    this.subcategoryInfo,
    this.workerName,
    this.image,
    this.video,
    this.audio,
    this.rating,
    this.feedback,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['id'],
      ticketCode: json['ticket_code'],
      title: json['title'] ?? 'No Title',
      description: json['description'] ?? '',
      status: json['status'] ?? 'Pending',
      priority: json['priority'] ?? 'Medium',
      scannedLocation: json['scanned_location'],
      attachmentUrl: json['attachment_url'],
      remarks: json['remarks'],
      createdAt: json['created_at']?.toString() ?? "",
      empName: json['emp_name'] ?? 'Unknown Employee',
      empPhone: json['emp_phone']?.toString(),
      floorNumber: json['floor_number']?.toString(),
      cabinNumber: json['cabin_number']?.toString(),
      empImage: json['emp_image'],
      categoryName: json['category_name'],
      subcategoryName: json['subcategory_name'],
      subcategoryInfo: json['subcategory_info'],
      workerName: json['worker_name'],
      image: json['image'],
      video: json['video'],
      audio: json['audio'],
      rating: json['rating'],
      feedback: json['feedback'],
    );
  }
}
