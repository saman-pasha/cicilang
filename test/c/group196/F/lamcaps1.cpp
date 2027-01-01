struct S { int v; void f(int i) { auto a = [this, this] { return v; }; auto b = [i, v = i] { return v + i; }; } };
void t(int i) {
  auto c = [](int x) { if (x) return 1; return 2.0; };
  auto e = [i, i] { return i; };
  auto f = [&i, i] { return i; };
  auto g = [=, i] { return i; };
  auto h = [&, &i] { return i; };
  auto k = [this] { return 0; };
  auto l = [=, &i] { return i; };
  auto m = [&, i] { return i; };
  auto o = [](int x) -> double { if (x) return 1; return 2.0; };
  auto p = [](int x) { if (x) return 'a'; return 'b'; };
}
