#include <cstdio>
#include <string>
#include <mutex>
struct T { int v; T(int x = 0) : v(x) { std::printf("+%d ", v); } T(const T &o) : v(o.v) { std::printf("c%d ", v); } ~T() { std::printf("-%d ", v); } int get() const { if (v == 3) throw 1; return v; } };
T h(int k) { return T(k); }
std::string mk(int n) { return std::string(100 + n, 'x'); }
struct G { std::mutex &m; G(std::mutex &x) : m(x) { m.lock(); } ~G() { m.unlock(); } }; G lk(std::mutex &m) { return G(m); }
struct R { T t; int z; }; R r(int k) { return {T(k), 1}; }
int main() { try { h(1), throw 2; } catch (int) { std::printf("caught\n"); } try { h(3).get(); } catch (int) { std::printf("caught\n"); } h(4).get(); std::printf("|\n");
  for (int i = 0; i < 100; i++) mk(i); std::mutex m; lk(m); lk(m); std::printf("%d\n", (int)m.try_lock()); m.unlock(); r(5); r(6), r(7).z; std::printf("|\n"); if (h(8), true) std::printf("in "); while (h(9), false) ; std::printf("|\n"); switch (h(10), 1) { case 1: h(11); } std::printf("|\n"); return 0; }
