extern "C" int printf(const char *, ...);
struct R { int id; R(int i) : id(i) { printf("+%d ", id); } R(const R &o) : id(o.id + 100) { printf("c%d ", id); } ~R() { printf("-%d ", id); } operator bool() const { return id > 2; } };
R get(int i) { return R(i); }
int boom(int i) { if (i > 0) throw i; return i; }
struct T { int n; T(const R &r) : n(r.id) {} };
void a(int k) { get(1), boom(k); printf("a "); }
void b(int k) { boom(k), get(2); printf("b "); }
void c(int k) { k > 5 ? get(3) : get(boom(k)); printf("c "); }
void d(int k) { for (int i = 0; i < 2; get(4 + i), boom(k), i++) printf("d%d ", i); }
void e(int k) { (void)get(8), (void)get(9), boom(k); printf("e "); }
void f(int k) { static_cast<void>(get(10)), static_cast<R>(get(11)), boom(k); printf("f "); }
int main() {
    void (*fs[])(int) = {a, b, c, d, e, f};
    for (auto g : fs) for (int k = 0; k < 8; k += 7) { try { g(k); } catch (int x) { printf("caught%d ", x); } printf("\n"); }
    return 0;
}
