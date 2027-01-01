struct N { N(double) = delete; N(int, int) {} N(char *); };
void f1(const N &);
void f2(N &&);
void f3(int, N x);
void f4(N); void f4(char *);
struct M { void m(N a); static void s(const N &b); M(N q); };
struct Q { explicit Q(double) = delete; Q(int, int); };
void f5(Q);
void k() { f1(1.5);
 f2(1.5);
 f3(1, 2.5);
 f4(2.5);
 M m = N(1, 2);
 m.m(1.5);
 M::s(1.5);
 M m2(1.5);
 M m3 = 2.5;
 f5(1.5);
 N n = 1;
 f3(1, 7);
 throw N(1.5);
}
N g1() { return {1.5}; }
