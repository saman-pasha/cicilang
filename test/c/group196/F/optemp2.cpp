extern "C" int printf(const char *, ...);
struct O { int id; O(int i) : id(i) { printf("+%d", id); } ~O() { printf("-%d", id); } O(const O &o) : id(o.id * 10) { printf("c%d", id); } O operator+(const O &o) const { return O(id + o.id); } int get() const { return id; } O twice() const { return O(id * 2); } };
O mk(int i) { return i; }
struct W { O a; };
int main() {
  { const O &r = mk(5) + mk(6); printf("r%d", r.id); } printf("\n");
  { const O &r = mk(5).twice(); printf("r%d", r.id); } printf("\n");
  { O r = mk(5).twice(); printf("r%d", r.id); } printf("\n");
  { O r = mk(5) + mk(6); printf("r%d", r.id); } printf("\n");
  { O &&r = mk(1) + mk(2) + mk(3); printf("r%d", r.id); } printf("\n");
  { int k = (mk(1) + mk(2)).get(); printf("k%d", k); } printf("\n");
  { W w{mk(1) + mk(2)}; printf("w%d", w.a.id); } printf("\n");
  { O a[2] = {mk(1).twice(), mk(3)}; printf("a%d", a[0].id); } printf("\n");
  { O r(mk(5).twice()); printf("r%d", r.id); } printf("\n"); { O r{mk(5) + mk(1)}; printf("r%d", r.id); } printf("\n"); { auto r = mk(2) + mk(1); printf("r%d", r.id); } printf("\n");
}
