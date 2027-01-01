namespace c { namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
using namespace b; using namespace a; int f(float); int f(short); } int main() { int (*p)(char) = c::f; c::f("a", 1); c::f; return 0; }
