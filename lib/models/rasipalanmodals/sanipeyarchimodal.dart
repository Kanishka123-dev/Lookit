class Sanimodel {
  Map<String, dynamic> data;

  Sanimodel(this.data);

  factory Sanimodel.fromJson(Map<String, dynamic> json) {
    return Sanimodel(json);
  }

  factory Sanimodel.empty() {
    return Sanimodel({});
  }
}

