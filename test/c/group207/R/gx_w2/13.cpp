namespace c { int f(int x);
int f(char *);
int f(long); }
int main() { c::f("a", 1); c::f; int (*p)(char) = c::f; return 0; }
