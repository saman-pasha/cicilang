// a null pointer constant's conversion to a pointer beside an integer's: ambiguous (1.6.214)
struct M { int k(long) { return 1; } int k(char *) { return 2; } M(double) {} M(int *) {} int j(int *) const { return 1; } int j(char *) const { return 2; } };
int f(int *) { return 1; } int f(char *) { return 2; }
int g(int, char *) { return 1; } int g(long, long) { return 2; }
int main() { M m(0); m.k(0); m.j(nullptr); f(nullptr); f(0); g(0, 0); return 0; }
int ol(long); int ol(char *); int ob(bool); int ob(char *); int od(double); int od(char *); int oi(int); int oi(char *); int op(void *); int op(char *);
int amb() { ol(0); ob(0); od(0); oi(0L); op(0); oi(__null); return oi(0); }
