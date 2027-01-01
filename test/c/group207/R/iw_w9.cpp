extern "C" int printf(const char *, ...);
template <class... T1> auto f7_1(T1... t1) {
  return (t1 < ...); }
int go1() { f7_1(1, 2, 3); }
template <class... T2> constexpr bool f2() { return (sizeof(T2) > ... > 0); }
int go2() { return f2<char, int>(); }
template <class... T3> constexpr bool f3(T3... t3) { return (t3 < ...); }
int go3() { f3(1); f3(1, 2);
  return f3(1, 2, 3); }
struct B4 { bool operator<(B4) const { return true; } }; B4 operator>(B4 a4, B4) { return a4; } template <class... T4> bool f4(T4... t4) { return (t4 < ...); } template <class... T4> bool g4(T4... t4) { (t4 > ...); return true; }
int go4() { f4(B4{}, B4{}); g4(B4{}, B4{}, B4{}); }
int main() { return 0; }
