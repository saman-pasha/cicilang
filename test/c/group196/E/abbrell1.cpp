extern "C" int printf(const char *, ...);
template <class T> concept Num = __is_integral(T);
int k(Num auto x) { return 1; }
int k(...) { return 3; }
template <Num T> int j(T x) { return 1; }
int j(...) { return 3; }
template <class T> requires Num<T> int m(T x) { return 1; }
int m(...) { return 3; }
int h(Num auto x) { return 1; }
int h(double) { return 3; }
int main() { 
 printf("%d\n", j("s"));
 printf("%d\n", m("s"));
 printf("%d\n", h(1.5));
 printf("%d %d %d\n", j(1), m(1), h(1));
 printf("%d\n", k("s"));
}
