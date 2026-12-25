// names of a class's base and of the library's templates beside later declarations of the same names (1.6.214)
#include <vector>
extern "C" int printf(const char *, ...);
using namespace std;
struct It : vector<int> { value_type v; int g(); };
int It::g() { value_type a = 3; size_type b = 4; return a + (int)b; }
vector w{1, 2, 3};
struct D2 { int f() { A a; a.k = 1; E e = E1; return a.k + e; } struct A { int k; }; enum E { E0, E1 }; };
namespace my { struct vector { char c; }; struct value_type { char c[3]; }; }
typedef double size_type;
struct A { int j; };
enum E { E7 = 7 };
int main() { It i; i.v = 5; size_type d = 2.5; my::vector mv; mv.c = 'x'; A a = {9}; printf("%d %d %d %d %g %c %d %d\n", i.v, i.g(), (int)w.size(), D2().f(), d, mv.c, a.j, (int)E7); return 0; }
