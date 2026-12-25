int g(int); int g(long); namespace n { int k(int); int k(char); }
int (*p)(long) = g; int (*q)(char) = n::k; int (&r)(int) = g;
int f(int (*)(int)); int h() { int (*a)(int) = &n::k; return a(1) + p(2) + q('c') + r(3) + f(g); }
int main() { return 0; }
