struct B1 { int x; bool operator==(const B1 &) const = default; };
struct B2 { int y; bool operator==(const B2 &) const = default; };
struct E0 { bool operator==(const E0 &) const = default; };
struct D1 : B1 { int a; bool operator==(const D1 &) const = default; };
struct D2 : B1, B2 { int a; bool operator==(const D2 &) const = default; };
struct D3 : E0, B2 { int a; bool operator==(const D3 &) const = default; };
struct B3 { int y; friend bool operator==(const B3 &, const B3 &) = default; };
struct D4 : B1, B3 { int a; friend bool operator==(const D4 &, const D4 &) = default; };
struct D5 : B1 { int a[2]; friend bool operator==(const D5 &, const D5 &) = default; };
struct D6 : B1, B2 { int a; bool operator==(const D6 &) const; };
bool D6::operator==(const D6 &) const = default;
int main() {
  D1 a{{1}, 2}, b{{2}, 2}; if (a == b || !(a == a)) return 1;
  D2 c{{1}, {2}, 3}, d{{1}, {3}, 3}, e{{4}, {2}, 3}; if (c == d || c == e || !(c == c)) return 2;
  D3 f{{}, {2}, 3}, g{{}, {3}, 3}; if (f == g || !(f == f)) return 3;
  D4 h{{1}, {2}, 3}, i{{1}, {3}, 3}, j{{4}, {2}, 3}; if (h == i || h == j || !(h == h)) return 4;
  D5 k{{1}, {2, 3}}, l{{2}, {2, 3}}, m{{1}, {2, 4}}; if (k == l || k == m || !(k == k)) return 5;
  D6 n{{1}, {2}, 3}, o{{1}, {3}, 3}; if (n == o || !(n == n)) return 6;
  constexpr D2 p{{1}, {2}, 3}, q{{1}, {3}, 3}; static_assert(p == p && !(p == q));
  constexpr D4 r{{1}, {2}, 3}, s{{1}, {3}, 3}; static_assert(r == r && !(r == s));
  return 0; }
