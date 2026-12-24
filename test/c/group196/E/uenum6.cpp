enum class E { t = 5 }; void f(int); struct S { int k; };
void a() { int x = t; }
void b() { int x; x = t; }
void c() { f(t); }
int d() { return t + 1; }
void e(int k) { switch (k) { case t: break; } }
bool g() { return t; }
E h() { return t; }
void i() { int v[2] = {t, 1};
  S s{t}; }
bool j(E x) { return x == t; }
int main() { if (t) return 1; }
