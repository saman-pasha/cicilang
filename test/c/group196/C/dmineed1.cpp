// A NESTED CLASS'S DEFAULT MEMBER INITIALIZER THAT THE CLASS AROUND IT NEEDS BEFORE IT IS COMPLETE (1.6.214; [class.mem.general]/7): by the
// constructor that `T()' asks, once a class, each of its members said, with a note of each constructor on the way
struct Engine {
  struct Options { int size = 4; bool fast = true; int plain; };
  Engine(Options o = Options());
  explicit Engine(int k, Options o = Options());
};
struct Holds {
  struct In { int v = 4; };
  struct Mid : In { };
  struct Arr {
    In q[2];
  };
  struct Own { int z = 2; In k; };
  static int f(Mid x = Mid());
  static int g(Arr x = Arr());
  static int h(Own x = Own());
};
namespace n { struct Deep { struct B { struct N { int u; int v = 4; }; B() = default; };
  template <class T> static int f(T t, B::N x = B::N()) { return x.v; }
  friend int q(B::N x) { return x.v; } }; }
struct Says { struct N { int v = 4; }; void f() noexcept(noexcept(N())); ~Says() noexcept(noexcept(N())); };
struct New { struct N { int v = 4; }; void f(N *p = new N); };
struct Arr2 { struct N { int v = 4; }; void f(N *p = new N[3]); };
struct Ctor { struct N { int v = 4; }; struct M { N n; M(N k = N()) : n(k) {} }; };
struct Named { typedef struct N { int v = 4; } T; using S = N; void f(T y = T()); void g(S y = S()); };
struct Dflt { struct N { int v = 4; N() = default; }; static int f(const N &x = N()); };
struct Nox { struct N { int v = 4; N() noexcept = default; }; static int f(const N &x = N()); };
struct Un { union U { int v = 4; char c; }; static int f(U x = U()); };
struct Fr { struct N { int v = 4; }; friend int fr(N x = N()) { return x.v; } };
struct Dt { struct N { int v = 4; }; ~Dt() noexcept(noexcept(N())); };
struct Outer { struct B { struct N { int v = 4; }; static int f(N x = N()); }; };
int main() { Engine e(3); return 0; }
