// ... a template's T that deduced one (1.6.214)
extern "C" int printf(const char *, ...);
template <class T> int len(T &&) { return sizeof(T); } template <class T> int le2(T &) { return sizeof(T); } template <class T> int le3(const T &) { return sizeof(T); } template <class T> int le4(T) { return sizeof(T); }
int main() { auto &&v = "fghi"; auto &w = "fghi"; const char (&x)[5] = "abcd"; int a[3]; auto &&b = a; auto &c = a; int (&d)[3] = a; const int ca[4] = {}; auto &e = ca;
 printf("%d %d %d %d %d %d %d\n", len(v), len(w), len(x), len(a), len(b), len(c), len(d)); printf("%d %d %d %d\n", len(e), le2(v), le2(b), le2(e)); printf("%d %d %d %d\n", le3(v), le3(b), le3(e), le3("z")); printf("%d %d %d\n", le4(v), le4(b), le4(e)); }
