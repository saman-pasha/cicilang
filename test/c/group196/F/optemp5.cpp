extern "C" int printf(const char *, ...);
struct Q { int a[2]; };
struct O { int id; O(int i) : id(i) { printf("+%d", id); } ~O() { printf("-%d", id); } O(const O &o) : id(o.id * 10) { printf("c%d", id); }
  explicit operator bool() const { return id > 0; } operator int() const { return id; } O operator-() const { return O(-id); } int operator~() const { return ~id; } O &operator++() { ++id; return *this; } int operator[](int i) const { return id + i; } int operator()(int k) const { return id * k; } const O *operator->() const { return this; } int operator*() const { return id; } O operator+(int k) const { return O(id + k); } bool operator<(const O &o) const { return id < o.id; } O &operator+=(int k) { id += k; return *this; } bool operator!() const { return id == 0; } };
O mk(int i) { return i; } int sq(int i) { return i * i; } O friendly(int i) { return O(i); } O operator*(const O &a, const O &b) { return O(a.id * b.id); }
#define L(...) { __VA_ARGS__; } printf("\n");
int main() {
  L(int k = ~mk(1); printf("k%d", k)) L(int k = mk(2)[3]; printf("k%d", k)) L(int k = mk(2)(3); printf("k%d", k)) L(int k = mk(4)->id; printf("k%d", k)) L(int k = *mk(5); printf("k%d", k))
  L(bool k = mk(1) < mk(2); printf("k%d", k)) L(++mk(6); printf("k")) L(mk(6) += 2; printf("k")) L(bool k = !mk(0); printf("k%d", k)) L(int k = -mk(3); printf("k%d", k))
  L(int k = mk(3); printf("k%d", k)) L(int k = sq(mk(3)); printf("k%d", k)) L(if (mk(1)) printf("y")) L(if (mk(1) && mk(2)) printf("y")) L(while (!mk(1)) printf("n")) L(int k = mk(1) ? 5 : 6; printf("k%d", k))
  L(int k = int(mk(7)) + 1; printf("k%d", k)) L(int k = static_cast<bool>(mk(7)); printf("k%d", k)) L(O k = mk(2) * mk(3); printf("k%d", k.id)) L(int k = (mk(2) * mk(3)).id; printf("k%d", k)) L(double d = mk(2); printf("%g", d))
  L(for (int i = 0; i < mk(2); i++) printf("i")) L(int k = 0; do k++; while (k < mk(2)); printf("k%d", k)) L(switch (mk(2)) { case 2: printf("two"); }) L(int a[3] = {1, 2, 3}; printf("a%d", a[mk(1)])) L((void) mk(1); printf("v"))
  L(int k = O(2)[1] + O(3)(2) + *O(4); printf("k%d", k)) L(int k = 1 + mk(2); printf("k%d", k)) L(printf("%d", mk(2) + 1 > 2 ? 1 : 0)) L(printf("p%d", (int)mk(8)))
}
