// a member of a plain struct's prvalue is an xvalue ([expr.ref]/6.2) (1.6.214)
extern "C" int printf(const char *, ...);
struct P { int a, b; int arr[2]; struct { int z; } in; }; P mk(int k) { return {k, k + 1, {k + 2, k + 3}, {k + 4}}; }
struct Fn { P operator()(int k) const { return mk(k); } static P st() { return mk(20); } };
int over(int &&) { return 1; } int over(const int &) { return 2; } int over(int &) { return 3; }
int main() { int &&m = mk(5).a; m += 2; int &&z = mk(6).in.z; int &&e = mk(7).arr[1]; const int &c = mk(8).b; P q = mk(1); Fn f;
  printf("%d %d %d %d\n", m, z, e, c); printf("%d %d %d %d %d\n", over(mk(1).a), over(q.a), over(mk(2).arr[0]), over(P{1, 2}.b), over(static_cast<P &&>(q).a));
  int &&g = f(9).b; int &&h = Fn::st().a; int &&k = P{30, 31}.b; auto &&l = mk(40).a; l++; auto &&w = mk(50); w.a++; printf("%d %d %d %d %d\n", g, h, k, l, w.a); }
