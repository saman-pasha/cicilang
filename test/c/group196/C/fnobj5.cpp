int f(double); void t(int (*)(int)); void t2(int (*)(int), int); void t2(int);
int main() { t(f); t2(f, 1); }
