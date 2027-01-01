extern "C" int printf(const char *, ...);
struct O { int id; O(int i) : id(i) { printf("+%d", id); } ~O() { printf("-%d", id); } O(const O &o) : id(o.id * 10) { printf("c%d", id); } operator bool() const { return id > 0; } int get() const { return id; } };
O mk(int i) { return i; }
int main() {
  { O p = mk(1) ? mk(2) : mk(3); printf("p%d", p.id); } printf("\n");
  { const O &p = mk(0) ? mk(2) : mk(3); printf("p%d", p.id); } printf("\n");
  { int p = mk(1) ? 2 : 3; printf("p%d", p); } printf("\n");
  { int p = mk(1).get() > 0 ? mk(4).get() : 3; printf("p%d", p); } printf("\n");
  { O p = mk(1).get() > 0 ? mk(2) : mk(3); printf("p%d", p.id); } printf("\n");
  { O a(7), b(8); O p = mk(1) ? a : b; printf("p%d", p.id); } printf("\n");
  { O a(7); O p = mk(1) ? a : mk(5); printf("p%d", p.id); } printf("\n");
  { O p = (mk(1), mk(2)); printf("p%d", p.id); } printf("\n");
}
