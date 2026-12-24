#include <cstdio>
struct A { int k; A(int q = 1) : k(q) { printf("A%d\n", k); } ~A() { printf("~A%d\n", k); } };
struct B { B(int q = 1) { if (q) throw q; } };
struct H { A a; B b; };
struct G { H h; A c; };
int main() {
  try { H h; } catch (int e) { printf("1 caught %d\n", e); }
  try { H h{A(2), B(3)}; } catch (int e) { printf("2 caught %d\n", e); }
  try { H h = {A(4), 5}; } catch (int e) { printf("3 caught %d\n", e); }
  try { H *h = new H; delete h; } catch (int e) { printf("4 caught %d\n", e); }
  try { H *h = new H{6, 7}; delete h; } catch (int e) { printf("5 caught %d\n", e); }
  try { G g; } catch (int e) { printf("6 caught %d\n", e); }
  try { H h[2] = {{1, 0}, {8, 9}}; } catch (int e) { printf("7 caught %d\n", e); }
  try { H h{1, 0}; printf("ok\n"); throw 5; } catch (int e) { printf("8 caught %d\n", e); }
  return 0;
}
