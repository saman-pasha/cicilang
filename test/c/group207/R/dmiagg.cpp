struct S { int k; S(int a = 0) : k(a) {} ~S() {} };
struct P { int x, y; };
struct Q { int id; int get() const { return id; } };
struct R { Q r{8}; P p[2] = {1, 2, 3, 4}; P q[2] = {{1, 2}, {3}}; S w[2] = {5, 6}; static const int c = 'a'; };
int main() { R r; return r.r.get() * 1000 + r.p[1].y * 100 + r.q[1].x * 10 + r.w[1].k + R::c == 8533 ? 0 : 1; }
