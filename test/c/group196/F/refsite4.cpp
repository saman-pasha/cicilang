struct A { int a; }; A mk(int); A &mk(long);
struct H { A &&r; H() : r(mk(1L)) {} }; struct G { A &&r; }; void f(A &&r = mk(1L));
int main() { G g{mk(1L)}; A &&x = mk(1L); return 0; }
