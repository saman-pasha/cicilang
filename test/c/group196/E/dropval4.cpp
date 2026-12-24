extern "C" int printf(const char *, ...);
struct R { int id; R(int i) : id(i) { printf("+%d ", id); } R(const R &o) : id(o.id + 100) { printf("c%d ", id); } ~R() { printf("-%d ", id); } operator bool() const { return id > 2; } };
R get(int i) { return R(i); }
int boom(int i) { if (i > 0) throw i; return i; }
int use(const R &r, int k) { return r.id + k; }
void a(int k) { int n = 0; while (use(R(1), boom(k * n)) < 3 && n < 3) printf("a%d ", n++); }
void b(int k) { int n = 0; do printf("b%d ", n++); while (use(get(2), boom(k * n)) > 9 || (n < 3 && get(3 + n))); }
void c(int k) { if (use(R(4), boom(k)) > 2) printf("c "); }
void d(int k) { switch (use(R(5), boom(k))) { case 5: printf("five "); break; default: printf("other "); } }
void e(int k) { for (use(R(6), 1); k < 9 && get(5); use(get(7), boom(k * 2 - 1)), k += 3) printf("e%d ", k); }
int main() {
    void (*fs[])(int) = {a, b, c, d, e};
    for (auto g : fs) for (int k = 0; k < 8; k += 7) { try { g(k); } catch (int x) { printf("caught%d ", x); } printf("\n"); }
    return 0;
}
