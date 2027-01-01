struct S { int a; S &m() const { return *this; } }; struct D : S { int b; }; struct H { S m; const S c; };
const S t = {3}; const D d = {{1}, 2};
S &u() { return t; }
S &gr = t;
int f1() { S &r = d; return r.a; }
int f2(const H *p) { S &r = p->m; return r.a; }
int f3(H *p) { S &r = p->c; return r.a; }
int f(S &x) { return x.a; }
int h(int, int &x) { return x; }
int f4() { const S k = {4}; return f(k); }
int f5() { const int k = 4; return h(1, k); }
int main() { return 0; }
