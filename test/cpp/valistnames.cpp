// a parameter of the variable argument list's type in a symbol, the target ABI's type (1.6.170)
typedef __builtin_va_list va_list; typedef __builtin_va_list __gnuc_va_list;
extern "C" int vprintf(const char *, va_list);
int f1(char *, va_list);
int f2(va_list, va_list);
int f3(const char *f, va_list ap, va_list *pp, int n);
namespace n { struct L { int m(va_list); static int s(const char *, __builtin_va_list); }; }
typedef va_list mylist;
int f4(mylist a, __gnuc_va_list b);
int f5(const char *f, ...) { va_list ap; __builtin_va_start(ap, f); int r = f1(0, ap) + f2(ap, ap) + f3(f, ap, &ap, 1) + n::L().m(ap) + n::L::s(f, ap) + f4(ap, ap) + vprintf(f, ap); __builtin_va_end(ap); return r; }
template<class T> int tf(T) { return 1; }
struct W { va_list l; };
int f6(W *w, const va_list &r, va_list const *cp) { return tf(w) + tf(&w->l) + tf(cp) + sizeof(r); }
