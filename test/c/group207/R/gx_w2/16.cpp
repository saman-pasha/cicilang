namespace c { int f(int x);
int f(char *);
int f(long); }
using c::f;
int main() { f("a", 1); f; int (*p)(char) = f; return 0; }
