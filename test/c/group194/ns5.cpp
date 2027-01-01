extern "C" int printf(const char *, ...); struct { union { int a; char c; int f() { return a; } } in; } nest = {{44}}; int main() { printf("%d\n", nest.in.f()); }
