// a class's value that is thrown away: a temporary of the statement, its destructor at the end
extern "C" int printf(const char *, ...);
struct R { int id; R(int i) : id(i) { printf("make %d\n", id); } R(const R &o) : id(o.id + 10) { printf("copy %d\n", id); } R(R &&o) noexcept : id(o.id + 100) { o.id = -1; printf("move %d\n", id); } ~R() { printf("~%d\n", id); } R twice() const { return R(id * 2); } int v() { return id; } R &self() { return *this; } virtual R virt() { return R(id + 1); } };
struct Q { int id; ~Q() { printf("~Q%d\n", id); } }; Q gq(int k) { return Q{k}; } R get(int k) { return R(k); } [[nodiscard]] R nod(int k) { return R(k); }
R thr(int k) { if (k) throw k; return R(k); } template <class F> void app(F f) { f(1); f(2); } struct Op { int k; R operator,(int j) { return R(k + j); } R operator()(int j) { return R(k * j); } R operator+(int j) { return R(k + j); } };
R (*fp)(int) = get; R &ref(R &r) { return r; }
int main() {
  R a(1); a.twice(); a.virt(); a.twice().twice(); fp(9); a.self(); ref(a); gq(3); printf("--\n");
  for (int i = 0; i < 2; get(100 + i), i++) { if (get(20 + i), i) continue; } printf("--\n"); for (get(30); a.id < 3; a.id++) ; printf("--\n");
  a.id > 2 ? get(40) : get(41); a.id > 5 ? (void)get(42) : (void)get(43); a.id && (get(44), true); printf("--\n");
  try { thr(5); } catch (int e) { printf("caught %d\n", e); } thr(0); printf("--\n");
  app([](int k) { return get(50 + k); }); app([](int k) { get(60 + k); }); Op o{7}; o, 1; o(3); o + 4; printf("--\n");
  int x = (get(70), gq(71), 5); printf("%d %d\n", x, get(72).v()); switch (get(73), x) { case 5: get(74); break; } if (x) get(75); else get(76); do get(77); while (0); R(get(78)); R b = R(get(79)); auto l = [] { return get(80); }(); printf("end\n");
}
