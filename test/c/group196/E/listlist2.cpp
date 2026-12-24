#include <initializer_list>
#include <cstdio>
struct P { int a; P(int x) : a(x) { } ~P() { std::printf("~%d ", a); } };
struct Mat { std::initializer_list<std::initializer_list<int>> m; };
static std::initializer_list<std::initializer_list<int>> gl = {{1, 2, 3}, {4}, {}};
int main() {
    std::initializer_list<std::initializer_list<int>> b = {{1, 2}, {3, 4, 5}, {}};
    for (auto &r : b) { for (int x : r) std::printf("%d ", x); std::printf("| "); }
    for (auto &r : gl) { for (int x : r) std::printf("%d ", x); std::printf("| "); }
    std::initializer_list<std::initializer_list<P>> q = {{P(1), 2}, {3}};
    for (auto &r : q) for (auto &x : r) std::printf("%d ", x.a);
    std::printf("end\n");
    Mat k = {{{1}, {2, 3}}};
    std::printf("%zu\n", k.m.size());
    std::initializer_list<int> arr[2] = {{1, 2}, {3}};
    std::printf("%zu %zu %d\n", arr[0].size(), arr[1].size(), *arr[1].begin());
    static std::initializer_list<std::initializer_list<double>> st = {{1.5}, {2.5, 3.5}};
    std::printf("%g\n", st.begin()[1].begin()[1]);
}
