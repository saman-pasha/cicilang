struct L { virtual int f() { return 1; } virtual ~L() {} int l = 1; }; struct R { virtual int g() const { return 2; } virtual ~R() {} int r = 2; };
struct Both : L, R { int f() override { return 10 + l; } int g() const override { return 20 + r; } };
R *make() { return new Both; } int use(R *p) { return p->g(); }
