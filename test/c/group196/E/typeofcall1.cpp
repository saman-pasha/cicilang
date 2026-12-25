extern "C" int printf(const char *, ...);
struct X { int k; X(int k) : k(k) {} double g() const { return k / 2.0; } X np() const { return X(k + 1); } int &r() { return k; } static long s(int i) { return i; } };
template <class T> double tt(T x) { __typeof__(x.g()) y = x.g(); __typeof__(x.np().g()) z = 0.5; __typeof__(T(3)) w(4); return y + z + w.g(); } template <class T> __typeof__(T(0) + 1) sm(T a) { return a; }
struct U { X x; U() : x(1) {} double f() { __typeof__(x.g()) y = x.g(); __typeof__(this->x.np()) z(3); return y + z.g(); } }; __typeof__(X(2).g()) gl = 0.75; double fn(__typeof__(X(2).g()) p) { return p; } typedef __typeof__(X::s(1)) L; X mk(int i) { return X(i); }
int main() { printf("%.2f %d\n", tt(X(5)), (int)sizeof(sm('a'))); U u; printf("%.2f %.2f %.2f %d\n", u.f(), gl, fn(1.25), (int)sizeof(L)); __typeof__(mk(3).k) i = 3; __typeof__(mk(3)) *p = &u.x; const __typeof__(mk(3)) q(9); __typeof__(u.x.r()) *ip = &i; *ip += 2; printf("%d %d %d\n", i, p->k, q.k); return 0; }
