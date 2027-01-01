struct St { int a; };
struct P1 { union { int al : 3; St s_; }; int w; };
struct P2 { union { int al; St s_; }; int w; };
P1 f(int w) { return P1{.s_ = St{3}, .w = w}; }
P2 g(int w) { return P2{.s_ = St{3}, .w = w}; }
