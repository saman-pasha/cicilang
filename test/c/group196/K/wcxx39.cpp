namespace std { template <class T> struct remove_reference { using type = T; }; template <class T> struct remove_reference<T &> { using type = T; }; template <class T> struct remove_reference<T &&> { using type = T; }; template <class T> constexpr typename remove_reference<T>::type &&move(T &&t) noexcept { return static_cast<typename remove_reference<T>::type &&>(t); } }
struct NT { NT(); NT(const NT &); NT(NT &&); NT &operator=(const NT &); NT &operator=(NT &&); ~NT(); int q; }; struct PO { int a; }; PO mp(); NT mk(); void take(NT);
NT pm() {
  NT s = std::move(mk());
  return std::move(s);
  }
NT rm(NT p) {
  return std::move(p);
  }
NT ret2(NT a, NT &b, const NT &c, NT &&d) {
  if (a.q) return std::move(b);
  if (b.q) return std::move(d);
  NT e(std::move(NT()));
  NT f;
  f = std::move(NT());
  return std::move(e);
  }
PO po(PO x) {
  PO y = std::move(mp());
  if (x.a) return std::move(x);
  return std::move(y);
  }
int ri(int i) {
  return std::move(i);
  }
struct H {
  NT m;
  void f() { m = std::move(m);
  this->m = std::move(this->m);
  } NT g() { return std::move(m);
  } };
void sm(NT &s, H &h) {
  s = std::move(s);
  int x = 1;
  x = x;
  s = s;
  h.m = std::move(h.m);
  x = std::move(x);
  (void)x;
  }
int lam() {
  auto lm = [](NT s) { return std::move(s);
  };
  return (int)lm(mk()).q + int(2.5) + static_cast<int>(3.5);
  }
template <class T> T tm(T t) {
  int k = (int)2.5;
  return std::move(t);
  } NT um() { return tm(mk());
  } int gg = (int)3.5;
