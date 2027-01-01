extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} X(const X &o) : k(o.k + 100) { printf("c%d ", k); } virtual X cp() const { return X(k + 1); } X np() const { return X(k + 2); } int operator+(int i) const { return k + i; } operator int() const { return k; } X operator-() const { return X(-k); } virtual ~X() { printf("~%d ", k); } int g() const { return k; } };
int n; X *mk() { ++n; static X x(1); return &x; } X &rf() { return *mk(); }
void eat(X x) { printf("e%d ", x.k); } void eatr(const X &x) { printf("r%d ", x.k); } void eatm(X &&x) { printf("m%d ", x.k); }
int main() {
  X (X::*pc)() const = &X::np; X (X::*pv)() const = &X::cp; X b(5);
  printf("%d\n", (b.*pc)().k); printf("%d\n", (b.*pc)().g()); printf("%d\n", (mk()->*pv)().k); printf("%d\n", (mk()->*pv)() + 3);
  printf("%d\n", mk()->cp().k); printf("%d\n", mk()->cp().g()); printf("%d\n", mk()->cp() + 4); printf("%d\n", (-mk()->cp()).k); printf("%d\n", (int)mk()->cp());
  mk()->cp(); printf("\n"); (mk()->*pv)(); printf("\n"); (void)mk()->cp(); printf("\n");
  eat(mk()->cp()); printf("\n"); eatr(mk()->cp()); printf("\n"); eatm(mk()->cp()); printf("\n"); eat((b.*pc)()); printf("\n"); eatr((b.*pc)()); printf("\n");
  { X t = mk()->cp(); printf("%d ", t.k); } printf("\n"); { const X &t = mk()->cp(); printf("%d ", t.k); } printf("\n"); { X &&t = (mk()->*pv)(); printf("%d ", t.k); } printf("\n");
  { X *q = new X(mk()->cp()); printf("%d ", q->k); delete q; } printf("\n"); { X a[2] = { mk()->cp(), (b.*pc)() }; printf("%d ", a[0].k + a[1].k); } printf("\n");
  if (mk()->cp()) printf("t\n"); int z = n ? mk()->cp().k : (b.*pc)().k; printf("%d\n", z); { X t = n ? mk()->cp() : b.np(); printf("%d ", t.k); } printf("\n"); (n ? mk()->cp() : b.np()).g(); printf("\n");
  printf("%d\n", [&] { return X(8); }().k); return n; }
X f1() { return mk()->cp(); } X f2(X &b, X (X::*p)() const) { return (b.*p)(); }
