int g(int); int g(long); int f(double (*)(int)); int f1(double (&)(int));
int main() { f(g); }
int m2() { f1(g); }
int m3() { double (&r)(int) = g; int (&r2)(long) = g; return r2(3); }
