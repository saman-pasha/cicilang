struct N {}; struct M : N {}; int adl(N, int) { return 1; } template<class T> int adl(T, char) { return 3; }
int f2(long, int) { return 1; } template<class T> int f2(T, long) { return 2; }
struct S { int f(N, int) { return 1; } template<class T> int f(T, char) { return 2; } };
int g1(N *, int) { return 1; } template<class T> int g1(T *, char) { return 2; }
int main() { M m; S s; 
 adl(m, 2);
 f2(1, 2);
 s.f(m, 1);
 g1(&m, 1);
 return 0; }
