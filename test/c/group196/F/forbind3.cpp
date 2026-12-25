extern "C" int printf(const char *, ...); int main() { int t = 0; for (using I = int; t < 3; t++) { I k = t; printf("%d ", k); } printf("%d\n", t); return 0; }
