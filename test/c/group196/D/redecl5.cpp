// types declared twice in the bodies of member functions, of a nested class's, a template's and a union's among them (1.6.214)
struct M {
  void f() { typedef int X; typedef char X; }
  M() { enum { P, P }; }
  ~M() { struct L { }; struct L { }; }
};
struct N {
  struct O { void f() { typedef int X; typedef char X; } };
  operator int() { typedef int Z; typedef long Z; return 0; }
};
union U { int a; void f() { typedef int X; typedef char X; } };
namespace n { class C { static void s() { using W = int; using W = char; } }; }
void f() { struct L { void g() { typedef int X; typedef char X; } }; }
