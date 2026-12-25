// clang++'s correction of a name that only a namespace or a class not around the use declares, `; did you mean 'n::Q'?' (1.6.214).
namespace alpha { struct Quantity { int k; }; int zone; int walk(int); typedef int Ticket; enum Bird { Wren = 2 }; }
Quantity first;
int f1() { Ticket t = 3; return t + zone + zone; }
int f2(int a) { return walk(walk(a)) + Wren; }
struct S3 : Quantity { Ticket t; Bird f(Ticket); };
int f4() { return sizeof(Ticket) + (Ticket) 3 + static_cast<Ticket>(4); }
namespace beta { namespace inner { long depth, deepest; struct Marble { static int seen; }; } int f5() { return depth; } }
long x6 = depth + deepest;
int x7 = Marble::seen;
int x8 = inner::depth;
namespace gamma { template <class T> struct Holder { T k; Holder(T a) : k(a) {} }; template <class T> T twice(T a) { return a + a; } }
Holder<int> *x9;
int f10() { return twice(3) + Holder(3).k; }
struct Outer { struct Nested { int g(); }; typedef int Number; enum Color { Red }; static int count; int plain; };
Nested x11;
