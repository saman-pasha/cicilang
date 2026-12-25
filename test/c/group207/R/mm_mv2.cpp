struct Pod { int a, b; }; int h(int c, const Pod &x) { Pod y = c ? throw 1 : x; return y.a; }
Pod g(int c, const Pod &x) { return c ? x : throw x; } 
Pod g2(int c, Pod x) { return c ? throw 1 : x; } 
Pod g3(int c, const Pod *x) { return c ? throw 1 : *x; } 
