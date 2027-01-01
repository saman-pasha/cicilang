class Key { friend class Bank; int k; explicit Key(int k) : k(k) {} public: int show() const { return k; } };
class Bank { public: Key key(int a) { return Key(a); } };

int f1() { Bank b; auto k = b.key(5); return k.show(); }
int f2() { Bank b; Key k = b.key(5); return k.show(); }
int f3() { Bank b; Key k(b.key(5)); return k.show(); }
int f4() { Bank b; Key k{b.key(5)}; return k.show(); }
int f5() { Bank b; const Key &k = b.key(5); Key c = k; Key d(k); return c.show(); }
class Key7 { int k; Key7(int k) : k(k) {} public: int show() const { return k; } static Key7 mk(int a) { return Key7(a); } };
int g1() { Key7 k = Key7::mk(1); return k.show(); }
int g2() { auto k = Key7::mk(1); return k.show(); }
int g3() { const auto k = Key7::mk(1); Key7 j = k; return j.show(); }
struct Bank3 { int m = 10; class Key { friend struct Bank3; int k; int pr() { return k; } public: Key(int k) : k(k) {} }; int key(int a) { Key q(a); return q.k + q.pr(); } };
int m3() { Bank3 k; return k.key(5); }
struct Bank4 { int m = 10; class Key { friend class Bank4; int k; Key(int k) : k(k) {} }; int key(int a) { Key q(a); return q.k; } int kk(int a) { return Key(a).k; } int kq(int a) { Key k = Key(a); return k.k; }};
int m4() { Bank4 k; return k.key(5); }
class Bank5 { class Key { int k; Key(int k) : k(k) {} friend class Bank5; }; int key(int a) { Key q(a); return q.k; } int kk(int a) { return Key(a).k; } int kq(int a) { Key k = Key(a); return k.k; } public: int all() { return key(1) + kk(2) + kq(3); } };
int m5() { Bank5 k; return k.all(); }
class Bank6 { int m = 10; class Key { friend class Bank6; int k; explicit Key(int k) : k(k) {} public: int show() const { return k; } }; public: Key key(int a) { return Key(a + m); } };
int m6() { Bank6 k; auto key = k.key(5); return key.show(); }
extern "C" int printf(const char *, ...); int main() { printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", f1(), f2(), f3(), f4(), f5(), g1(), g2(), g3(), m3(), m4(), m5(), m6()); }
