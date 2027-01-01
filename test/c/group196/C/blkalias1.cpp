// 1.6.214: a temporary of one item by a block's alias of a struct and of a class, and an enumeration's own unary *
extern "C" int printf(const char *, ...);
struct P { int id; }; struct C { struct L { int k; }; struct M { int v; int f() const { return v; } }; int n = 3; int operator<<(L l) const { return l.k + n; } }; template <int N> struct T { struct In { int z; int g() const { return z + N; } }; };
enum class Op { a, b }; struct Info { int k; }; constexpr Info table[] = {{4}, {5}}; constexpr const Info &operator*(Op o) { return table[int(o)]; } enum Pl { x, y }; int operator*(Pl p) { return 9 + p; } struct I { Op op; };
template <int N> int through(I i) { const Info &r = *i.op; return r.k * 10 + (*i.op).k + N; } static_assert((*Op::b).k == 5);
template <class Q> int inst(Q) { using W = typename T<4>::In; using V = C::M; return W{1}.g() * 10 + V{2}.f(); }
int main() { using L = C::L; using A = P; typedef C::M M; using Z = T<2>::In; C c; const L k = L{2}; printf("%d %d %d %d\n", c << L{4}, A{5}.id, M{6}.f(), Z{7}.g()); printf("%d %d %d %d\n", k.k, A(8).id, M(9).f(), inst(0)); I i{Op::b}; Pl p = y; printf("%d %d %d\n", (*i.op).k, *p, through<1>(i)); }
