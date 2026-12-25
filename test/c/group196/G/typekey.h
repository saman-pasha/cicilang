template <class T> struct Key { static int n; int v; int get() { return v + ++n; } }; template <class T> int Key<T>::n = 0;
template <class A, class B> struct Same { static const int v = 0; }; template <class A> struct Same<A, A> { static const int v = 1; };
int over(unsigned long) { return 1; } int over(unsigned int) { return 2; } int over(long) { return 3; } int over(int) { return 4; } int over(unsigned char) { return 5; } int over(signed char) { return 6; }
template <class T> int tk(T) { return sizeof(T) * 10 + Key<T>().get(); }
struct Own { std::size_t s; size_t t; std::uint32_t u; uint32_t w; std::ptrdiff_t p; ptrdiff_t q; std::time_t x; time_t y; std::int8_t a; int8_t b; };
int main() {
  Own o{}; std::vector<size_t> v1{1, 2}; std::vector<std::size_t> v2 = v1; std::map<std::uint32_t, size_t> m1; std::map<uint32_t, std::size_t> &m2 = m1; m2[3] = 4; tm t0{}; std::tm t1 = t0; t1.tm_year = 5; max_align_t *ma = nullptr; std::max_align_t *mb = ma;
  Key<size_t> k1{1}; Key<std::size_t> &k2 = k1; Key<uint32_t> *k3 = nullptr; Key<std::uint32_t> *k4 = k3; int s = 0; s += k1.get(); s += k2.get();
  std::printf("%d%d%d%d%d%d%d\n", Same<size_t, std::size_t>::v, Same<uint32_t, std::uint32_t>::v, Same<ptrdiff_t, std::ptrdiff_t>::v, Same<time_t, std::time_t>::v, Same<tm, std::tm>::v, Same<max_align_t, std::max_align_t>::v, Same<FILE, std::FILE>::v);
  std::printf("%d %d %d %d %d %d %d %d %d %d\n", over(o.s), over(o.t), over(o.u), over(o.w), over(o.p), over(o.q), over(o.x), over(o.y), over(o.a), over(o.b));
  std::printf("%zu %zu %d %d %d %d %d\n", v2.size(), m1[3], t1.tm_year, tk(o.s), tk(o.t), Key<unsigned long>::n, s); return mb != nullptr || k4 != nullptr;
}
