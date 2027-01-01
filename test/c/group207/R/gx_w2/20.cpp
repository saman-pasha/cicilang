namespace a { int f(int x); 
int f(char *); }
namespace b { int f(double x);
int f(long); }
namespace d { using namespace a; using namespace b; 
int f(float); 
int f(short);
int g() { f("a", 1); f; int (*p)(char) = f; return 0; } } int main() { }
