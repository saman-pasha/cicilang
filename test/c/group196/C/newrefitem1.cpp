struct A { int a; }; static A ga{3}; A mk(int k) { return A{k}; } A &mk(long) { return ga; } struct G { A &r; }; bool c;
int main() { G arr[2] = {{ga}, {mk(1L)}}; G g1{mk(1L)}; return arr[1].r.a; }
int m2() { A &r5 = c ? mk(1L) : ga; return r5.a; }
int m3() { auto l = [&q = mk(1L)] { return q.a; }; return l(); }
int m4() { G *p = new G{mk(1L)}; delete p; return 0; }
