template <class T> struct U { int f(T &r = 5) { return r; } int g(const T &r = 5) { return r; } U(int, T &r = 7) {} static int h(T &&r = 5) { return r; } };
template <class T> int k(T &r = 5) { return r; }
int main() { int i = 0; U<int> u(1, i); int a = u.f(i) + u.g() + u.h() + k<int>(i); return a; }
