const int d[2] = {4, 5};
struct R { int a, b; }; const R r = {2, 3};
enum { E = d[0], F = r.b };
struct B { int x : d[0]; unsigned y : r.a; };

static const int t2[2] = {7, 8};
enum { G = t2[1] };
struct S { static const int t[2]; static constexpr int u[2] = {1, 2}; };
const int S::t[2] = {3, 4};
enum { H = S::u[1] };
enum { I = S::t[1] };
int x = 3; const int dyn[2] = {x, 8}; enum { V = dyn[1] };
enum class Ec : int { p = d[1], q };
template <int N> struct Q { enum { v = d[N] }; };
int k = Q<1>::v;
static_assert(d[0] == 4);
void g(int v) { switch (v) { case d[0]: break; } int loc[r.a]; (void)loc; }
