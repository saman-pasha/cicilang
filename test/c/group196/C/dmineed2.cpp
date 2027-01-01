// ... by the braces of an aggregate, which leave the member out where they stand, at each use and the first member alone (1.6.214)
struct Two {
  struct N { int u; int v = 4; int w = 5; };
  static int f(N x = N{});
  static int g(N x = {});
  static int h(const N &x = { 3 });
  int i(N *p = new N{});
  static int j(int k = N{ 3, 4 }.w + N{ 3, 4, 5 }.w);
};
struct Inner { struct N { int v = 4; }; struct M { int k; N n; }; struct D : N { }; struct A { N a[2]; };
  void f(M y = { 1 });
  void g(M y = { 1, {} });
  void h(M y = { 1, { 2 } });
  void i(D y = {});
  void j(A y = {}); };
#if __cplusplus < 202002L
struct Dflt { struct N { int v = 4; N() = default; }; static int f(const N &x = {}); };
#endif
struct Un { union U { int v = 4; char c; }; static int f(U x = {}); static int g(U x = { 3 }); };
struct Both { struct N { int v = 4; }; static int f(int a, int b = N().v + N{ 2 }.v, int c = N{}.v); };
int main() { return 0; }
