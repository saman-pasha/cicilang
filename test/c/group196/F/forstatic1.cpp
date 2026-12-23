extern "C" int printf(const char *, ...);
int f() { int n = 0; for (static int q = 0; q < 3; q++) n++; return n; }
int main() { printf("%d\n", f()); printf("%d\n", f()); for (thread_local int z = 0; z < 2; z++) printf("z"); return 0; }
