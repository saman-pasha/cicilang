struct S { int m; void f(int i) {
  auto a = [this, this] { };
  auto b = [=, this] { };
  auto c = [&, this] { };
  auto d = [=, *this] { };
  auto e = [=, &i] { };
  auto g = [&, i] { };
  auto h = [i, i = 2] { };
  auto j = [i = 1, i] { };
  auto k = [i = 1, &i = i] { };
  auto l = [=, i = 1] { };
  auto n = [&, &i = i] { };
  auto o = [i = 1](int i) { };
  auto q = [i, i, &i](int i) { };
  auto r = [&i,
    i](int j,
    int i) { };
  auto s = [i](auto i) { };
  auto t = [=, i, &i, i] { };
  auto u = [this, *this] { };
  auto v = [i, i]<class T>(T i) { return i; };
  v(1);
} };
template<class T> void g(T i) { auto a = [i, i] { }; auto b = [i](int i) { }; }
void h() { g(1); g(2.5); }
int f(int i) {
  auto a = [k = i, k = 2] { };
  auto b = [i = 1, i = 2] { };
  auto c = [&i = i, i = 2] { };
  auto d = [i = 1, &i = i] { };
  auto e = [k = 1, &k = i] { };
  auto g = [k = 1, k = i, k = 3] { };
  return 0;
}
