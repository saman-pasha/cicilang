template <class A, class B> struct same { static constexpr bool v = false; }; template <class A> struct same<A, A> { static constexpr bool v = true; }; template <class T> T &&dv(); struct S { int &&r; int m; const int c; int &l; }; int &&f(); S mk(); int &&g = 4; namespace n { int &&q = 5; }
template <class T> bool t(T &&x) { return same<decltype((x)), int &>::v; }
int main() { int &&o = 1; S s{static_cast<int &&>(o), 2, 3, o}; S *p = &s; int k = 7; const int &&co = 2;
  static_assert(same<decltype((o)), int &>::v && same<decltype(o), int &&>::v && same<decltype((s.r)), int &>::v && same<decltype((p->r)), int &>::v && same<decltype((f())), int &&>::v && same<decltype((static_cast<S &&>(s).m)), int &&>::v, "a");
  static_assert(same<decltype((s.l)), int &>::v && same<decltype((g)), int &>::v && same<decltype((n::q)), int &>::v && same<decltype((::g)), int &>::v && same<decltype((co)), const int &>::v && same<decltype((dv<int>())), int &&>::v, "b");
  auto l = [&o](auto &&y) { return same<decltype((y)), int &>::v && same<decltype((o)), int &>::v; }; decltype((o)) d = k; d = 9; return k + t(3) + l(4) - 11; }
