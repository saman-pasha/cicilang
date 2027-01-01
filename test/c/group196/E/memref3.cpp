enum { a, b, z }; struct S { int a; static int z; const int c = 1;
int &m() const { return z; } int &k() { return z; } };
struct D : S { int &q() { return a; }
int &r() const { return a; }
int &n() { return c; } int &nq() { return S::c; }
int &nr() const { return S::a; }
int &nn() { return this->c; } }; int S::z;
struct U { int &r; int b; int &g() const { return r; }
int &h() const { return b; } };
