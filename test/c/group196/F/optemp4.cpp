extern "C" int printf(const char *, ...);
int trace = 0; int t(int x) { trace = trace * 10 + x; return x; }
struct O { int id; O(int i) : id(i) { printf("+%d", id); } ~O() { printf("-%d", id); } O(const O &o) : id(o.id * 10) { printf("c%d", id); } operator bool() const { return id > 0; } O operator+(const O &o) const { return O(id + o.id); } };
O mk(int i) { return i; }
int main() {
  int a = t(1) + t(2) * t(3); int b = (t(4), t(5)); bool c = t(0) && t(6); bool d = t(7) || t(8); printf("%d %d %d %d %d\n", a, b, c, d, trace);
  { if (O x{1}; x) printf("y"); else printf("n"); printf(";"); while (O y = mk(0)) break; for (O z(2); z.id < 4; z.id++) printf("z"); printf("\n"); }
  { const O &r = mk(5) + mk(6); printf("r%d", r.id); } printf("\n"); { O p = mk(1) ? mk(2) : mk(3); printf("p%d", p.id); } printf("\n"); { auto f = [o = mk(4)](int k) { return o.id + k; }; printf("f%d", f(1)); } printf("\n");
  { struct L { O a, b; }; L l{mk(1), O(2)}; L m = l; printf("m%d%d", m.a.id, m.b.id); } printf("\n"); { O arr[3] = {1, 2, 3}; printf("a%d", arr[2].id); } printf("\n");
  { try { O q(8); throw mk(9); } catch (const O &e) { printf("e%d", e.id); } } printf("\n"); { static O s(3); printf("s"); } goto end; { O never(1); } end: printf("\n"); switch (O k = mk(2); k.id) { case 2: printf("two"); break; default: printf("def"); } printf("\n");
}
