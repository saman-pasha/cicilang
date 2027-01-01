struct K { int v; K(); K(int); ~K(); };
struct V { virtual ~V(); V(int); V(); };
struct Q : V, virtual K { int m; Q() : V(m), m(1) {} Q(int) : K(m) { m = 2; } };
struct R : virtual Q { int n; R() : K(n), Q(1), n(2) {} };
Q q; R r;
