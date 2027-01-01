namespace c { int f(int x);
int f(char *);
int f(long); }
namespace c {
int f(short, short, short);
int f(int x) { return x; } 
int g() { f("a", 1); f; int (*p)(char) = f; return 0; } } int main() { }
