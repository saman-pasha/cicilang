struct P { int a, b; };
int h(P); 
int f1() { h({ 1 2 }); h({ { 1 2 }, 3 }); return h(P{ 1 2 }); }
const P cp = { 1 2 };
int f2() { const P p = { 1 2 }; auto x = { 1 2 }; const P &r = { 1 2 }; return p.a + r.a; }
int f3() { P p{ 1 2 }; P q = P{ 1, 2 3 }; return p.a + q.b + zz; }
P f4() { return { 1 2 }; }
