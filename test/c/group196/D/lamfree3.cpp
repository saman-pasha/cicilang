extern "C" int printf(const char *, ...);
struct T { int n; T(int k) : n(k) {} T(const T &o) : n(o.n) { printf("copied %d\n", n); } };
int main() { T z(5); T i(7); auto a = [=] { return [z = 2] { return z; }(); }; auto b = [=] { int s = 0; for (int i = 0; i < 3; i++) s += i; return s; }; auto c = [=] { if (int z = 4) return z; return 0; }; printf("%d %d %d\n", a(), b(), c()); int k = 3; auto d = [=] { if (k > 1) { int k = 9; return k; } return 0; }; printf("%d %d %d %d %d\n", d(), (int) sizeof(a), (int) sizeof(b), (int) sizeof(c), (int) sizeof(d)); return 0; }
