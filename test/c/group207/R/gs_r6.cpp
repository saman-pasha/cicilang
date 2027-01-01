#include <cstdio>
#include <vector>
#include <string>
struct T { int id; T(int i) : id(i) { printf("+%d ", i); } T(const T &o) : id(o.id + 100) { printf("c%d ", id); } T(T &&o) : id(o.id + 200) { printf("m%d ", id); } ~T() { printf("-%d ", id); } int v() const { printf("v%d ", id); return id; } };
static std::vector<int> gv{1, 2}; std::vector<int> &ref(const T &t) { return gv; } std::vector<int> val(const T &t, int n) { return std::vector<int>(n, t.id); } struct H { std::vector<int> v; T t; const std::vector<int> &get(const T &) const { return v; } };
int ga[3] = {4, 5, 6}; int (&arr(const T &))[3] { return ga; } struct S { const char *a, *b; const char *begin() const { return a; } const char *end() const { return b; } }; S view(const T &t) { static const char s[] = "xy"; return {s, s + 2}; }
int main() {
  for (int x : ref(T(1))) printf("[%d] ", x); printf("\n"); for (int x : val(T(2), 2)) printf("[%d] ", x); printf("\n"); for (int &x : (T(3).v(), gv)) printf("[%d] ", x++); printf("\n");
  H h{{7, 8}, T(4)}; for (auto &x : h.get(T(5))) printf("[%d] ", x); printf("\n"); for (int x : arr(T(6))) printf("[%d] ", x); printf("\n"); for (char c : view(T(7))) printf("[%c] ", c); printf("\n");
  for (char c : std::string("ab") + std::string("c")) printf("[%c] ", c); printf("\n"); for (const auto &s : std::vector<std::string>{"p", "q"}) printf("[%s] ", s.c_str()); printf("\n"); for (int x : T(8).v() ? gv : gv) { if (x == 2) continue; printf("[%d] ", x); } printf("\n"); for (auto &&[a, b] : std::vector<std::pair<int, int>>{{1, 2}, {3, 4}}) printf("[%d %d] ", a, b); printf("\n");
  try { for (int x : ref(T(9))) throw T(10); } catch (T &t) { printf("caught %d ", t.id); } printf("\n"); return 0; }
