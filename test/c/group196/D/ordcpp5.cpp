extern "C" int printf(const char *, ...);
void *operator new(__SIZE_TYPE__, void *p) noexcept { return p; }
struct Log { static int n; int id; Log(int i = 0) : id(i) { printf("+%d ", id); } Log(const Log &o) : id(o.id + 100) { printf("c%d ", id); } Log(Log &&o) : id(o.id + 200) { o.id = -1; printf("m%d ", id); } Log &operator=(const Log &o) { id = o.id; printf("=%d ", id); return *this; } Log &operator=(Log &&o) { id = o.id; o.id = -2; printf("M%d ", id); return *this; } ~Log() { printf("-%d ", id); n++; } }; int Log::n = 0;
struct A { Log l; Log arr[2]; int k; A() : l(1), arr{ 2, 3 }, k(0) {} A(const A &) = default; }; struct B : A { Log m{ 9 }; B() {} B(const B &b) : A(b), m(b.m) {} };
Log f(Log x) { return x; } Log g() { Log a(20), b(21); return a.id > 5 ? a : b; } Log h(bool t) { if (t) return Log(30); Log z(31); return z; }
struct It { int i; int operator*() const { return i; } It &operator++() { ++i; return *this; } bool operator!=(const It &o) const { return i != o.i; } }; struct Rg { Log l; int n; It begin() const { return { 0 }; } It end() const { return { n }; } }; Rg mk(int n) { return { Log(40), n }; }
int cnt(const Log &a, const Log &b = Log(50)) { return a.id + b.id; }
int main() {
  { B b; printf("|\n"); B c(b); printf("|\n"); } printf("\n"); { Log a(10); Log b = f(a); printf("|"); Log c = f(Log(11)); printf("|"); Log d = f(static_cast<Log &&>(a)); printf("| %d %d %d %d\n", a.id, b.id, c.id, d.id); } printf("\n");
  { Log a = g(); printf("|"); a = h(true); printf("|"); a = h(false); printf("|\n"); } printf("\n"); for (int x : mk(3)) printf("%d ", x); printf("\n"); printf("%d ", cnt(Log(60))); printf("\n"); { Log *p = new Log[2]{ 70, 71 }; delete[] p; Log *q = new Log(72); q->~Log(); new (q) Log(73); delete q; } printf("\n");
  { const Log &r = Log(80); Log &&s = Log(81); printf("%d %d ", r.id, s.id); } printf("\n"); int i = 0; do { Log t(90 + i); if (i == 1) continue; printf("b "); } while (++i < 3); printf("\n"); { Log a(1), b(2); Log &r = (i ? a : b); r = b; printf("%d ", a.id); a = static_cast<Log &&>(b); } printf("\n"); switch (Log z(5); z.id) { case 5: { Log y(6); break; } default: Log w(7); } printf("\n%d\n", Log::n); return 0; }

