#include <stdio.h>
struct S { int n = 0; virtual S &p(int k) { n += k; return *this; } virtual S &operator<<(int k) { n = n * 10 + k; return *this; } virtual void z() = 0; virtual ~S() {} }; struct T : S { void z() override { n = 0; } T &p(int k) override { n -= k; return *this; } };
int f(S &s, int i) { (i ? s << 1 : s) << 2; (i ? s : s.p(4)).p(1); S &r = i ? s << 5 : s.p(6); r.n++; return s.n; }
int main() { T t; S &s = t; int a = f(s, 0), b = f(s, 1); printf("%d %d\n", a, b); t.p(1).p(2); T &u = t; u.p(1).p(3); (s << 1) << 2; }
