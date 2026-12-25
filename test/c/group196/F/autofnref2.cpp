int g(int x) { return x + 1; }
int main() { auto &r = g; auto *p = g; auto q = g; const auto &c = g; auto &&f = g; decltype(g) &d = g; int (&e)(int) = g; auto &r2 = e; return r(1) + p(1) + q(1) + c(1) + f(1) + d(1) + e(1) + r2(1) - 16; }
