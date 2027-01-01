struct S { static int f(int x); static int f(char *);
static int f(long); int g(int x); int g(char *); int g(long); };
int main() { S s; S::f("a", 1); S::f; int (*p)(char) = S::f; s.g("a", 1); return 0; }
