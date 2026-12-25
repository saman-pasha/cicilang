struct S { int a; long b[4]; }; int f(int &r, const long &c, S s, const S &t) { r += c; return s.a + t.a; }
struct A { int (*cb)(int &, const long &, S, const S &); int go(int &k) { S s{4}; return cb(k, 3, s, S{5}); } int g2(int &k) { S s{4}; return (*cb)(k, 3, s, S{5}); } int g3(int &k) { S s{4}; return this->cb(k, 3, s, S{5}); } int g4(int &k) { auto l = [&] { return cb(k, 3, S{4}, S{5}); }; return l(); } };
int main() { A a{f}; int k = 1; int r = a.go(k) + a.g2(k) + a.g3(k) + a.g4(k) + a.cb(k, k, S{1}, S{2}); return r - 39 + k - 26; }
