template <typename T> concept Small = sizeof(T) <= 4;
template <typename T, int N> concept Fits = sizeof(T) <= N;
Small auto
k()
{
  int a = 1;
  return 1.5;
}
template <typename T> Small auto t(T x) {
  return x;
}
struct S {
  Small auto m() {
    return 2.5;
  }
  Fits<4> auto n() const { return 1L; }
  static Small auto s(bool b) { if (b) return 1.5; return 2.5; }
  static Small auto ok(bool b) { if (b) return 1; return 2; }
};
Small auto v() { }
int main() {
  auto l = []() -> Small auto { return 1.5; };
  t(1);
  t(2.5);
  S s;
  return s.ok(true) - 1;
}
