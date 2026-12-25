struct M { template <class T> int m(T) = delete; int m(int) { return 1; } template <class T> static int s(T) = delete; };
struct N { template <class T> N(T) = delete; N(int, int) {} };
int k() { M m; m.m(1); m.m(1.5); M::s(2); N n(1, 2); N z(3); N y = 'a'; return 0; }
