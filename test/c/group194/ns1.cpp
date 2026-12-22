extern "C" int printf(const char *, ...); struct { struct { int a; int f() { return a; } } in; } nest = {{44}}; int main() { printf("%d\n", nest.in.f()); }
