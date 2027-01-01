namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
using namespace b; using namespace a; int main() { int (*p)(char) = f; return 0; }
