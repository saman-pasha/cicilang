extern "C" int printf(const char *, ...);
struct O { int id; O(int i) : id(i) { printf("+%d", id); } ~O() { printf("-%d", id); } O(const O &o) : id(o.id * 10) { printf("c%d", id); } };
struct In { O v; In(int i) : v(i) {} operator const O &() const { return v; } const O &get() const { return v; } };
In mki(int i) { return i; } O mk(int i) { return i; } int use(const O &o) { return o.id; } int two(O a, const O &b) { return a.id * 10 + b.id; }
struct S { int s; S(const O &o) : s(o.id) {} S(const O &a, O b) : s(a.id + b.id) {} int f(const O &o) const { return s + o.id; } static int g(O o) { return o.id; } };
int dflt(const O &o = mk(7), O p = 8) { return o.id + p.id; }
#define L(...) { __VA_ARGS__; } printf("\n");
int main() {
  L(int k = use(mki(1)); printf("k%d", k)) L(int k = mki(1).get().id; printf("k%d", k)) L(int k = two(mk(1), mk(2)); printf("k%d", k)) L(S s = mk(3); printf("s%d", s.s)) L(S s(mk(3), mk(4)); printf("s%d", s.s)) L(int k = S(mk(1)).f(mk(2)); printf("k%d", k)) L(int k = S::g(5); printf("k%d", k)) L(int k = dflt(); printf("k%d", k)) L(int k = dflt(2); printf("k%d", k))
  L(O *p = new O(mk(1)); printf("n"); delete p) L(O a[2] = {mk(1), 2}; printf("a%d", a[1].id)) L(const O &r = mki(2); printf("r%d", r.id)) L(const O &r = mk(1).id > 0 ? mk(2) : mk(3); printf("r%d", r.id)) L(auto f = [](O o) { return o.id; }; printf("f%d", f(mk(6)) + f(1)))
  L(const int &r = mk(4).id; printf("r%d", r)) L(O &&r = O(4); printf("r%d", r.id)) L(throw_: printf("t")) L(int k = use(mk(1)) + use(mk(2)); printf("k%d", k)) L(bool b = use(mk(0)) && use(mk(2)); printf("b%d", b))
  try { throw O(3); } catch (O o) { printf("c%d", o.id); } printf("\n"); try { throw mk(4); } catch (O &o) { printf("c%d", o.id); } printf("\n"); try { O a(1); O b(mk(2)); throw 5; } catch (int) { printf("i"); } printf("\n");
}
