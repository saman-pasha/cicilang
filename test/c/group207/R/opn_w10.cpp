#include <compare>
extern "C" int printf(const char *, ...);
struct V1 { int k; bool operator==(int p) const { return k == p; } bool operator!=(int p) const { return k != p; } };
int run1() { V1 v{3}; return 3 == v; }
struct V2 { int k; };
bool operator==(V2 a, int p) { return a.k == p; }
bool operator!=(V2 a, int p) { return a.k != p; }
int run2() { V2 v{3}; return 3 == v; }
struct V3 { int k; bool operator==(int p) const { return k == p; } bool operator!=(int p) { return k != p; } };
int run3() { V3 v{3}; return 3 == v; }
struct B4 { int k; bool operator!=(int p) const { return k != p; } };
struct V4 : B4 { bool operator==(int p) const { return k == p; } };
int run4() { V4 v; v.k = 3; return 3 == v; }
struct V5 { int k; };
template <class T> bool operator==(V5 a, T p) { return a.k == p; }
template <class T> bool operator!=(V5 a, T p) { return a.k != p; }
int run5() { V5 v{3}; return 3 == v; }
struct V6 { int k; friend bool operator==(V6 a, int p) { return a.k == p; } };
bool operator!=(V6 a, int p) { return a.k != p; }
int run6() { V6 v{3}; return 3 == v; }
struct V7 { int k; template <class T> bool operator==(T p) const { return k == p; } template <class T> bool operator!=(T p) const { return k != p; } };
int run7() { V7 v{3}; return 3 == v; }
struct V8 { int k; bool operator==(const int p) const { return k == p; } bool operator!=(int p) const { return k != p; } };
int run8() { V8 v{3}; return 3 == v; }
struct V9 { int k; bool operator==(int p) const { return k == p; } bool operator!=(int p) const { return k != p; } };
int run9() { V9 v{3}; return 3 != v; }
template <class T> struct V10 { T k; bool operator==(T p) const { return k == p; } bool operator!=(T p) const { return k != p; } };
int run10() { V10<int> v{3}; return 3 == v; }
struct V11 { int k; };
int run11() { V11 v; auto r = v <=> v;
  auto s = v <=> 1;
  auto t = v < v; return 0; }
struct V12 { int k; std::strong_ordering operator<=>(int p) const { return k <=> p; } };
int run12() { V12 v; const char *s = "a"; auto r = s <=> v; auto t = v <=> s; bool b = s < v; return 0; }
int main() { return 0; }
