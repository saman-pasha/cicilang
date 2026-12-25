// ... in a file of its own, since clang++ corrects fifty names of a file: a class's names, a declarator's path, a template's dependent call and a name of two namespaces (1.6.214).
namespace alpha { struct Quantity { int k; }; int zone; struct Later { ~Later(); }; }
struct Outer { struct Nested { int g(); }; typedef int Number; enum Color { Red }; static int count; int plain; };
Number f12() { Number n = 3; return n; }
Color f13() { return Red; }
int f14() { return count; }
int Nested::g() { return 3; }
namespace gamma { template <class T> T twice(T a) { return a + a; } }
template <class T> T f15(T a) { Quantity b; return twice(a) + b.k + zone; }
int x16 = f15(3);
Later::~Later() { }
namespace delta { int both; } namespace epsilon { int both; }
int f17() { return both; }
struct S18 { int a = zone; int f() { return zone; } };
auto x19 = [](Quantity q) { return q.k; };
template <class T> T f20(T a) { return later(a); }
int later(int);
int x21 = f20(3);
