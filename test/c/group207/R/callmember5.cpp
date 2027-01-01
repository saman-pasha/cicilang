int &f(); int h();
struct M { static int f() { return 1; } static int &g; static int &e; static int &h(); }; int &M::g = f(); int &M::e = h();
