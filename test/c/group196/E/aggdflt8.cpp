extern "C" int printf(const char *, ...);
struct T { int a; T(int x) : a(x) { printf("+%d ", x); } ~T() { printf("-%d ", a); } int g() const { return a; } }; struct O3 { int j; int k = T(4).g(); };
int main() { O3 q{}; O3 r = {1}; printf("%d %d\n", q.k, r.k); }
