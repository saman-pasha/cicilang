extern "C" int printf(const char *, ...);
struct B {}; struct D : B {}; struct E : D {};
template<class T, class U> int pt(T, U *) { return 1; } template<class T> int pt(T, void *) { return 4; }
template<class T, class U> int pb(T, U *) { return 1; } template<class T> int pb(T, B *) { return 4; }
template<class T, class U> int rb(T, U &) { return 1; } template<class T> int rb(T, B &) { return 4; }
template<class T, class U> int vb(T, U) { return 1; } template<class T> int vb(T, B) { return 4; }
template<class T, class U> int cb(T, U *) { return 1; } template<class T> int cb(T, const char *) { return 4; }
template<class T, class U> int fl(T, U) { return 1; } template<class T> int fl(T, bool) { return 4; } template<class T> int fl(T, double) { return 5; }
template<class T> int vv(T, void *) { return 1; } template<class T> int vv(T, const void *) { return 2; } template<class T> int vv(T, bool) { return 3; }
template<class T> int bb(T, B *) { return 1; } template<class T> int bb(T, D *) { return 2; } template<class T> int bb(T, void *) { return 3; }
template<class T> int br(T, const B &) { return 1; } template<class T> int br(T, const D &) { return 2; }
int main() { char c = 0; D d; B b; E e; const char cc = 0; const int ci = 0; printf("%d %d %d %d\n", pt(1, &c), pt(1, (void *)&c), pb(1, &d), pb(1, &b)); printf("%d %d %d %d %d %d\n", rb(1, d), rb(1, b), vb(1, d), vb(1, b), cb(1, &c), cb(1, &cc)); printf("%d %d %d %d\n", fl(1, 2), fl(1, true), fl(1, 1.f), fl(1, 2.0));
  printf("%d %d %d\n", vv(1, &c), vv(1, &ci), vv(1, true)); printf("%d %d %d %d %d %d\n", bb(1, &e), bb(1, &d), bb(1, &b), bb(1, &c), br(1, e), br(1, b)); }
