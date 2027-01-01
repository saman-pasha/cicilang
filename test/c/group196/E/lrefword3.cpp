namespace n { struct S { template <class T> int f(T t) { enum { V = sizeof(t) }; return V; }
  static void g(int u) {
    enum : char { W = u }; } };
  void h(int a) {
    enum { X = a };
    auto l = [](int w) {
      enum { Y = w }; return (int) Y; }; } }
struct Q { int m; void f(int p); };
void Q::f(int p) {
  enum { K = p };
}
void j(const int c, int &r) {
  enum { K = c };
  enum { L = r };
  { int w = 3;
    enum { M = 1 + w }; } }
