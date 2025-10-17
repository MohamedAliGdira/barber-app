class PolicyItem {
  final String title;
  final String content;
  bool isExpanded;

  PolicyItem({
    required this.title,
    required this.content,
    this.isExpanded = false,
  });
}
