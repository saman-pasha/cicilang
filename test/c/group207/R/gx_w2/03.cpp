namespace a { int f(int x); int f(char *); }
namespace b { int f(double x); int f(long); }
int f(float); int f(short); 
using namespace a; using namespace b; int main() { int (*p)(char) = f; return 0; }
