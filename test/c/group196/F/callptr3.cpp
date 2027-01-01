typedef void (&RI)(int &, int); typedef int (*FP)(int); typedef FP GP; void a(RI r, GP g) { r(1); g(1, 2); r(1, 2, 3); }
template <class T> T ap(T (*f)(T), T t) { return f("x"); }
int f(int); int k(int, const char *); int main() { return ap(f, 3); }
