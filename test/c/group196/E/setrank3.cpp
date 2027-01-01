struct N {}; struct M : N {}; 
struct S { int f(N, int) { return 1; } template<class T> int f(T, char) { return 2; } static int g(long, int) { return 1; } template<class T> static int g(T, long) { return 2; } S(N, int) {} template<class T> S(T, char) {} int c(int) { return 1; } template<class T> int c(T) const { return 2; } int operator()(N, int) { return 1; } template<class T> int operator()(T, char) { return 2; } };
int main() { M m; N n; S s(n, 1);
 s.f(m, 1);
 S::g(1, 2);
 S t(m, 1);
 s.c('a');
 s(m, 1);
 return 0; }
