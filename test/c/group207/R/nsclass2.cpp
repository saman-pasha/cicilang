// A NAMESPACE THAT HOLDS A CLASS OF ITS OWN NAME, and an array's bound by a namespace's name that another namespace's scoped enumeration has.
extern "C" int printf(const char *, ...);
namespace n { struct n { int k; static int s() { return 3; } }; int g(int p) { return p; } n mk() { return n{ 9 }; } }
namespace m { enum class e { t = 5 }; } namespace e { enum { t = 11 }; }
int a[e::t];
int main() { printf("%d %d %d %d\n", n::g(2), n::mk().k, n::n::s(), (int) (sizeof a / sizeof *a)); return 0; }
