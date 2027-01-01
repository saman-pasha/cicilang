int gi = 3; int ga[3]; struct A { int m; } go; struct R { int &r; int k; }; struct Q { int *p; int (&a)[3]; A &o; int k; constexpr int kk() const { return k + 1; } };
constexpr R r = {gi, 4}; constexpr int k = r.k; constexpr Q q{&gi, ga, go, 7}; static_assert(q.k == 7 && q.kk() == 8 && q.p == &gi && &r.r == &gi && &q.o == &go);
struct C { int &r; int k; constexpr C(int &x, int y) : r(x), k(y) {} }; constexpr C c(gi, 9); static_assert(c.k == 9); constexpr const int &cr = gi; static_assert(&cr == &gi);
int main() { r.r = 5; int a[k + q.k + c.k]; q.a[1] = 2; c.r++; static int st; static constexpr R l = {st, 6}; int b[l.k]; l.r = 1; return gi - 6 + (sizeof a - 80) + (sizeof b - 24) + st - 1 + ga[1] - 2; }
