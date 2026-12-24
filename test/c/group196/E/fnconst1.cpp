extern "C" int printf(const char *, ...);
template <class T> int kind(T *) { return 1; } template <class R, class... As> int kind(R (*)(As...)) { return 100 + sizeof...(As); } template <class T> int kc(const T *) { return 2; } template <class T> int kc(T *) { return 1; } template <class T> int kc(T) { return 0; }
int add3(int a, int b, int c) { return a + b + c; } int none() { return 0; } template <class T> int ko(const T *) { return 1; } int ko(...) { return 2; }
int main() { int i; const int c = 1; printf("%d %d %d %d %d %d %d %d\n", kind(add3), kind(&add3), kind(none), kind(&i), kc(add3), kc(&i), kc(&c), ko(add3)); }
