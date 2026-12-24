extern "C" int printf(const char *, ...); int main() { int k = 2; enum { P = 1, Q = P * k }; printf("%d\n", Q); }
