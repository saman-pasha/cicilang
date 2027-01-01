#include <cstdio>
#include <vector>
#include <ranges>
int all(std::vector<int> v) { return v.size(); } template <class T> int take(T t) { return (int)t.size() + 10; } template <class... C> int drop(C... c) { return sizeof...(c) + 20; } int join(std::vector<int> v, int k = 1) { return v[0] * k; }
int main() { std::vector<int> v{ 5, 6, 7 }; printf("%d %d %d %d %d %d\n", all(v), take(v), drop(v), drop(1, v), join(v), join(v, 3)); return 0; }
