// the pure virtuals that leave a class abstract, once a class (1.6.214)
struct Ab { virtual void f() = 0; virtual int g(int) = 0; };
struct Ac : Ab { void f(); };
Ab a;
struct H { Ab m; int k; };
struct H2 { Ac m2[2]; };
int f() { Ac b; new Ab; return 0; }
struct Fi final { }; struct Fj : Fi { };
int g() { return Ab().g(1); }
void h(Ab p) { }
Ac r();
