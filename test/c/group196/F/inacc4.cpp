struct Z0 { Z0() = delete; };
struct Hz { Z0 z; };
Hz hz[3];
void f() { Hz a[3]; }
Z0 zz[2];
class M1 { M1 &operator=(const M1 &); public: M1(); };
void g() { M1 a, b; a = b; }
class M4 { M4 &operator=(int); public: M4(); };
void g2() { M4 a; a = 3; }
