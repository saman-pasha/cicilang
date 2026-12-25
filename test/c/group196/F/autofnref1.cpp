int g(int x) { return x + 1; } int a[3] = {1, 2, 3}; struct S { int k; } s{5};
int main() { auto &r = static_cast<int (&)(int)>(g); auto &q = static_cast<int (&)[3]>(a); auto &z = static_cast<S &>(s); z.k = 6; auto &w = (int (&)[3])a; auto &v = *&g; auto &u = (g); auto &t = *&a;
 return r(1) - 2 + (int)sizeof q - 12 + s.k - 6 + (int)sizeof w - 12 + v(1) - 2 + u(1) - 2 + (int)sizeof t - 12; }
