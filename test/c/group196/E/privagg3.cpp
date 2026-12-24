class P { int a; public: int b; }; struct Q { int z; }; struct D : private Q { int w; }; struct H { P p; int k; };
struct V { virtual int f() { return 1; } int b; }; struct X { int b; protected: int a; };
P g = {1, 2};
V gv = {1, 2};
P mk() { return {1, 2}; }
int f1() { D d = {{1}, 2}; return d.w; }
int f2() { H h = {{1, 2}, 3}; return h.k; }
int f3() { P p{1}; return p.b; }
int f4() { X x = {1, 2}; return x.b; }
int h(P p) { return p.b; }
int f5() { return h({1, 2}); }
int main() { return 0; }
