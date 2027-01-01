struct S { int v; }; using T = S; typedef int I; T make(int k) { return T{k}; } I sm(I, const I); extern "C" int printf(const char *, ...);
S (&r)(int) = make; int (&q)(int, int) = sm; int sm(int a, int b) { return a * b; } int call(S (&f)(int), int k) { return f(k).v; }
int main() { S (&l)(int) = make; printf("%d %d %d %d\n", r(1).v, q(2, 3), l(4).v, call(make, 5)); }
