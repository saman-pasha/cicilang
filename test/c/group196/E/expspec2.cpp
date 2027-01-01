extern "C" int printf(const char *, ...);
struct P { template <class U> int conv(U u) { return 4; } template <class U> static int st() { return sizeof(U); } template <int N> int num() { return N; } };
template <> int P::conv(double u) { return 44; }
template <> int P::conv<char>(char u) { return 45; }
template <> int P::st<int>() { return 400; }
template <> int P::num<3>() { return 300; }
template <class T> struct Q { template <class U> int conv(U u) { return 4; } template <class U> static int st() { return sizeof(U); } template <class U> int decl(U); };
template <class T> template <class U> int Q<T>::decl(U) { return 5; }
template <> template <> int Q<int>::conv(double u) { return 54; }
template <> template <> int Q<int>::conv<char>(char u) { return 55; }
template <> template <> int Q<int>::st<long>() { return 500; }
template <> template <> int Q<int>::decl(char) { return 6; }
int main() { P p; printf("%d %d %d %d %d %d %d\n", p.conv(1), p.conv(1.5), p.conv('a'), P::st<int>(), P::st<char>(), p.num<3>(), p.num<4>());
  Q<int> q; Q<long> r; printf("%d %d %d %d %d\n", q.conv(1), q.conv(1.5), q.conv('a'), Q<int>::st<long>(), Q<int>::st<char>());
  printf("%d %d %d %d\n", r.conv(1.5), Q<long>::st<long>(), q.decl('a'), q.decl(1)); }
