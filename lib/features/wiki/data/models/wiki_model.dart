class WikiSummaryModel {
  final String title;
  final String extract;
  final String? thumbnailUrl;
  final String? pageUrl;

  const WikiSummaryModel({
    required this.title,
    required this.extract,
    this.thumbnailUrl,
    this.pageUrl,
  });

  factory WikiSummaryModel.fromJson(Map<String, dynamic> json) {
    return WikiSummaryModel(
      title: json['title']?.toString() ?? '',
      extract: json['extract']?.toString() ?? '',
      thumbnailUrl: json['thumbnail']?['source']?.toString(),
      pageUrl: json['content_urls']?['desktop']?['page']?.toString(),
    );
  }
}
