/// 两个标签同时出现在同一条笔记里的次数。
class TagLink {
  const TagLink({required this.a, required this.b, required this.weight});

  final String a;
  final String b;
  final int weight;
}
