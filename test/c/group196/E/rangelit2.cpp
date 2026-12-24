extern "C" int printf(const char *, ...);
struct P { int a, b; }; struct D { int k; D(int i) : k(i) { printf("+%d ", k); } ~D() { printf("-%d ", k); } }; using A3 = int[3]; typedef D D2[2]; template <class T> using Ar = T[2];
constexpr int sum() { int s = 0; for (int x : A3{1, 2, 3}) s += x; for (int x : (int[]){4, 5}) s += x; return s; } static_assert(sum() == 15);
template <class T> T tot() { T t = 0; for (T x : Ar<T>{1, 2}) t += x; return t; }
int main() {
    for (int x : (int[]){4, 5, 6}) printf("%d ", x); for (auto [a, b] : (P[]){{1, 2}, {3, 4}}) printf("%d%d ", a, b); for (auto &x : A3{7, 8, 9}) x++, printf("%d ", x);
    for (const D &d : D2{1, 2}) printf("d%d ", d.k); printf("%d %g\n", tot<int>(), tot<double>());
}
