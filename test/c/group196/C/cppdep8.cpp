struct S { [[deprecated("m")]] int m; int k; };
S g1{1, 2}; S g2 = {3};
struct P { S s; }; P g3{{1, 2}}; static const S g4 = {1, 1}; int z() { static S g5 = {1}; return g5.k + g4.k; }
