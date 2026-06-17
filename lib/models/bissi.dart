class Bissi {
  final int id;
  final String title;
  final String? description;
  final String? image;
  final double monthlyAmount;
  final int totalMonths;
  final int totalSlots;
  final int occupiedSlots;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool status;
  final bool isLocked;
  final bool? userHasMembership;
  final DateTime? createdAt;

  Bissi({
    required this.id,
    required this.title,
    this.description,
    this.image,
    required this.monthlyAmount,
    required this.totalMonths,
    required this.totalSlots,
    this.occupiedSlots = 0,
    this.startDate,
    this.endDate,
    this.status = true,
    this.isLocked = false,
    this.userHasMembership,
    this.createdAt,
  });

  factory Bissi.fromJson(Map<String, dynamic> json) {
    return Bissi(
      id: _parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString(),
      image: json['image']?.toString(),
      monthlyAmount: _parseDouble(json['monthly_amount']),
      totalMonths: _parseInt(json['total_months']),
      totalSlots: _parseInt(json['total_slots']),
      occupiedSlots: _parseInt(json['occupied_slots']),
      startDate: json['start_date'] != null ? DateTime.tryParse(json['start_date'].toString()) : null,
      endDate: json['end_date'] != null ? DateTime.tryParse(json['end_date'].toString()) : null,
      status: json['status'] == null ? true : _parseBool(json['status']),
      isLocked: _parseBool(json['is_locked']),
      userHasMembership: json['user_has_membership'] != null ? _parseBool(json['user_has_membership']) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) return value.toLowerCase() == 'true' || value == '1';
    return false;
  }

  int get availableSlots => totalSlots - occupiedSlots;
  double get totalAmount => monthlyAmount * totalMonths;
  bool get hasAvailableSlots => !isLocked && availableSlots > 0;
  double get fillPercentage => totalSlots > 0 ? (occupiedSlots / totalSlots) * 100 : 0;

  String get imageUrl {
    if (image == null || image!.isEmpty) return '';
    if (image!.startsWith('http')) return image!;
    return 'https://jewellery.turnkeyinfotech.live/storage/$image';
  }

  String get statusLabel {
    if (!status) return 'Inactive';
    if (isLocked) return 'Locked (Full)';
    if (availableSlots <= 0) return 'Full';
    return 'Active';
  }
}

class BissiMember {
  final int id;
  final int bissiId;
  final int userId;
  final int? slotNumber;
  final String status;
  final DateTime? joinedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? rejectionReason;
  final Bissi? bissi;
  final List<BissiPayment>? payments;
  final double? paidAmount;
  final double? pendingAmount;
  final BissiPayment? nextPayment;

  BissiMember({
    required this.id,
    required this.bissiId,
    required this.userId,
    this.slotNumber,
    required this.status,
    this.joinedAt,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
    this.bissi,
    this.payments,
    this.paidAmount,
    this.pendingAmount,
    this.nextPayment,
  });

  factory BissiMember.fromJson(Map<String, dynamic> json) {
    return BissiMember(
      id: Bissi._parseInt(json['id']),
      bissiId: Bissi._parseInt(json['bissi_id']),
      userId: Bissi._parseInt(json['user_id']),
      slotNumber: json['slot_number'] != null ? Bissi._parseInt(json['slot_number']) : null,
      status: json['status']?.toString() ?? 'pending',
      joinedAt: json['joined_at'] != null ? DateTime.tryParse(json['joined_at'].toString()) : null,
      approvedAt: json['approved_at'] != null ? DateTime.tryParse(json['approved_at'].toString()) : null,
      rejectedAt: json['rejected_at'] != null ? DateTime.tryParse(json['rejected_at'].toString()) : null,
      rejectionReason: json['rejection_reason']?.toString(),
      bissi: json['bissi'] != null ? Bissi.fromJson(json['bissi']) : null,
      payments: json['payments'] != null 
          ? (json['payments'] as List).map((p) => BissiPayment.fromJson(p)).toList() 
          : null,
      paidAmount: json['paid_amount'] != null ? Bissi._parseDouble(json['paid_amount']) : null,
      pendingAmount: json['pending_amount'] != null ? Bissi._parseDouble(json['pending_amount']) : null,
      nextPayment: json['next_payment'] != null ? BissiPayment.fromJson(json['next_payment']) : null,
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  String get statusDisplay {
    switch (status) {
      case 'pending': return 'Pending Approval';
      case 'approved': return 'Active Member';
      case 'rejected': return 'Rejected';
      case 'left': return 'Left';
      default: return status;
    }
  }

  int get paidMonths => payments?.where((p) => p.status == 'paid').length ?? 0;
}

class BissiPayment {
  final int id;
  final int bissiMemberId;
  final int monthNumber;
  final double amount;
  final DateTime? dueDate;
  final DateTime? paidDate;
  final String status;
  final String? paymentMethod;
  final String? transactionId;
  final String? notes;

  BissiPayment({
    required this.id,
    required this.bissiMemberId,
    required this.monthNumber,
    required this.amount,
    this.dueDate,
    this.paidDate,
    required this.status,
    this.paymentMethod,
    this.transactionId,
    this.notes,
  });

  factory BissiPayment.fromJson(Map<String, dynamic> json) {
    return BissiPayment(
      id: Bissi._parseInt(json['id']),
      bissiMemberId: Bissi._parseInt(json['bissi_member_id']),
      monthNumber: Bissi._parseInt(json['month_number']),
      amount: Bissi._parseDouble(json['amount']),
      dueDate: json['due_date'] != null ? DateTime.tryParse(json['due_date'].toString()) : null,
      paidDate: json['paid_date'] != null ? DateTime.tryParse(json['paid_date'].toString()) : null,
      status: json['status']?.toString() ?? 'pending',
      paymentMethod: json['payment_method']?.toString(),
      transactionId: json['transaction_id']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending';
  bool get isOverdue => status == 'overdue' || (isPending && dueDate != null && dueDate!.isBefore(DateTime.now()));

  String get statusDisplay {
    switch (status) {
      case 'paid': return 'Paid';
      case 'pending': return isOverdue ? 'Overdue' : 'Pending';
      case 'overdue': return 'Overdue';
      case 'waived': return 'Waived';
      default: return status;
    }
  }
}
