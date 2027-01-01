template <class T> struct V { int a() { return 5; } };
template <> struct V<int> { int a(); int k(int); };
int V<int>::b() { return 1; }
int V<int>::a(int) { return 1; }
int V<int>::k(int) const { return 1; }
template <> int V<long>::c() { return 5; }
template <> int V<char>::a(int) { return 5; }
