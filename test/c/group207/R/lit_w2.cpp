template <char... C> int operator""_c(int);
template <class T> int operator""_g(T);
template <char... C> int operator""_c1() { return sizeof...(C); }
template <int N> struct Fs { char d[N]; constexpr Fs(const char (&s)[N]) : d{} { } }; template <Fs f> int operator""_fs() { return sizeof(f.d); }
int main() { return 12_c1 + "abc"_fs; }
