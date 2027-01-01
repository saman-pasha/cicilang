struct Mid { int q; Mid(int a) : q(a) {} };
struct Agg { int a, b; Agg() = default; Agg(int x) : b(x), a(b) {} };
class K { int a; public: K(int x) : a(x) {} };
