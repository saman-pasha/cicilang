// ... in a static member's initializer, an inline static's own, an enumerator, a static assertion, a member's array bound and its decltype (1.6.214)
struct Stat { struct N { int v = 4; }; static constexpr int k = N().v; };
struct Stat2 { struct N { int v = 4; }; static inline N s; static N t; };
struct Stat3 { struct N { int v = 4; }; static inline N s[2]; };
struct Stat4 { struct N { int v = 4; }; static inline N s{}; static inline N t = {}; };
struct Enum { struct N { int v = 4; }; enum { X = 3,
  Y = noexcept(N()) }; };
struct Asrt { struct N { int v = 4; }; static_assert(noexcept(N()), "n"); };
struct Bound { struct N { int v = 4; }; int z[sizeof(N{})]; };
struct Decl { struct N { int v = 4; }; int a;
  decltype(N()) w; };
struct Order { struct N { int v = 4; };
  static int f(N x = N()) { return x.v; }
  int h(N x = N{}) { return x.v; }
  static constexpr int k = N().v; };
struct NxD { struct N { int v = 4; N() noexcept = default; }; decltype(N()) *w; static_assert(noexcept(N()), "x"); };
void block() { struct A { struct N { int v = 4; }; static int f(N x = N()) { return x.v; } }; A::f(); }
int main() { return 0; }
