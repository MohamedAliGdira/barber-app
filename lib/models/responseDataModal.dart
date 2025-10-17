class ResponseData {
  bool? status;
  String? output;

  ResponseData({this.status, this.output});

  ResponseData.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    output = json['output'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['output'] = this.output;
    return data;
  }
}
