enum E : char { A = 1, B = 2 };
int loc() { enum E { A = 11 }; struct L { E e; int A2(E x = A) { return x; } } l = {A}; return l.A2(); }
int loc2() { enum G { AA = 11 }; struct L { G e; int A2(G x = AA) { return x; } } l = {AA}; return l.A2(); }
