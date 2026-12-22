extern "C" int printf(const char *, ...);
struct D { int v; D(int k) : v(k) { if (k == 1) throw 7; } ~D() { printf("~D%d ", v); } };
int f(int k) { thread_local D d(k); return d.v++; }
int g() { for (int i = 0; i < 3; i++) { thread_local D d = D(8); d.v += i; if (i == 2) return d.v; } return 0; }
namespace n { template <class T> int h(T x) { thread_local T c(x); return ++c.v; } }
struct A { int x, y; int s() const { return x + y; } };
int ag(int k) { thread_local A a = {k, 2}; return a.x++ + a.s(); }
int main() { try { f(1); } catch (int e) { printf("c%d ", e); } printf("%d ", f(2)); printf("%d ", f(1)); printf("%d %d ", g(), g()); printf("%d %d ", n::h(D(4)), n::h(D(9))); printf("%d %d\n", ag(1), ag(5)); }
