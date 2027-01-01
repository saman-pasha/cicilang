extern "C" int printf(const char *, ...);
struct T { int v; T(int v = 0) : v(v) { printf("T%d ", v); } T(const T &o) : v(o.v) { printf("c%d ", v); } ~T() { printf("~%d ", v); } }; struct P { int a; T b; long c = 4; };
P mkp(int k) { return {k, T(k + 1)}; } struct Q { P p; int z; }; Q mkq(int k) { return {{k, T(k + 1)}, 5}; }
int main() { int i = 1; { const int &q = mkp(16).b.v; printf("%d\n", q); } { const int &q = mkq(17).p.a; printf("%d\n", q); } { const T &q = mkq(18).p.b; printf("%d\n", q.v); } { int &&q = mkq(19).p.b.v; q++; printf("%d\n", q); } { auto &&q = mkq(20).p.b.v; printf("%d\n", q); } { const int &q = (i, mkp(16).b.v); printf("%d\n", q); }  { const int &q = i ? mkq(1).p.b.v : mkq(2).p.b.v; printf("%d\n", q); } { const int &q = P{3, T(4)}.b.v; printf("%d\n", q); } }
