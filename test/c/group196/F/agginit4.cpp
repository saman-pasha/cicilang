struct P { int a, b; };
struct Q { P p; int k = 3; };
struct H { Q p; H(P x) : p(x, 2) {} };
struct G { P p; G() : p(1) {} };
