extern "C" int printf(const char *, ...);
struct V1 { int k; bool operator==(int p) const { return k == p; } };
int go1() { V1 v{3}; return (3 == v) * 2 + (4 != v); }
struct V2 { int k; };
bool operator==(V2 a, int p) { return a.k == p; }
int go2() { V2 v{3}; return (3 == v) + 2 * (3 != v); }
struct V3 { int k; bool operator==(int p) const { return k == p; } bool operator!=(long p) const { return k != p; } };
int go3() { V3 v{3}; return 3 == v; }
struct V4 { int k; };
bool operator==(V4 a, int p) { return a.k == p; }
namespace n4 { bool operator!=(V4 a, int p) { return a.k != p; } }
int go4() { using namespace n4; V4 v{3}; return 3 == v; }
struct V5 { int k; bool operator!=(int p) const { return k != p; } };
bool operator==(V5 a, int p) { return a.k == p; }
int go5() { V5 v{3}; return 3 == v; }
struct V6 { int k; friend bool operator==(V6 a, int p) { return a.k == p; } friend bool operator!=(V6 a, int p) { return a.k != p; } };
int go6() { V6 v{3}; return 3 == v; }
struct V7 { int k; friend bool operator!=(V7 a, int p) { return a.k != p; } };
bool operator==(V7 a, int p) { return a.k == p; }
int go7() { V7 v{3}; return 3 == v; }
struct V8 { int k; template <class T> bool operator==(T p) const { return k == p; } bool operator!=(int p) const { return k != p; } };
int go8() { V8 v{3}; return 3 == v; }
struct V9 { int k; bool operator==(const int &p) const { return k == p; } bool operator!=(int p) const { return k != p; } };
int go9() { V9 v{3}; return 3 == v; }
struct V10 { int k; bool operator==(int p) const { return k == p; } bool operator==(long p) const { return k == p + 1; } bool operator!=(int p) const { return k != p; } };
int go10() { V10 v{3}; return (3 == v) + 2 * (2 == v); }
struct V11 { int k; bool operator==(int p) const { return k == p; } bool operator!=(int p) const { return k != p; } };
int go11() { V11 v{3}; return (v == 3) + 2 * (v != 3); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
}
