extern "C" int printf(const char *, ...);
#include <utility>
#include <cstddef>
namespace m0 {
struct P; struct Q; struct T;
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { operator unsigned() const { return {}; } };
struct Q { int a; int b; };
struct T { T() { } template <class X> T(X) { } };
inline int f(T) { return 1; }
template <class X> int f(X) { return 2; }
template <class X> int f(X &) { return 3; }
inline int f(T &&) { return 4; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("- ");
  printf("%d ", f(&cp));
  printf("%d ", f(t));
  printf("%d ", f('a'));
  printf("%d ", f(ct));
  printf("%d ", f(1l));
  printf("%d ", f(&i));
  printf("- ");
  printf("%d ", f(nullptr));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n"); }
}
namespace m1 {
struct P; struct Q; struct T;
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { int a; int b; };
struct Q { operator long() const { return {}; } };
struct T { T() { } T(unsigned) { } };
inline int f(const T &, Q &) { return 1; }
inline int f(P &&, const Q &) { return 2; }
inline int f(P, Q) { return 3; }
inline int f(T, const P &) { return 4; }
inline int f(T, T &&) { return 5; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("%d ", f(x, std::move(t)));
  printf("- ");
  printf("- ");
  printf("%d ", f(i, 1l));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", f({{}}, 1));
  printf("%d ", f(1, P()));
  printf("%d ", f(t, p));
  printf("- ");
  printf("\n"); }
}
namespace m2 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { int a = 1; double b = 2; };
struct Q { Q() { } Q(double) { } Q(const char *, bool) { } };
struct T { T() { } T(long) { } };
inline int f(T &) { return 1; }
inline int f(const double &) { return 2; }
inline int f(Q &&) { return 3; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("%d ", f(1));
  printf("%d ", f(std::move(q)));
  printf("%d ", f(1.5));
  printf("- ");
  printf("- ");
  printf("%d ", f(i));
  printf("%d ", f({{}}));
  printf("%d ", f({"s", 1}));
  printf("%d ", f(e0));
  printf("%d ", f(x));
  printf("- ");
  printf("%d ", f(1l));
  printf("\n"); }
}
namespace m3 {
struct P; struct Q; struct T;
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { P() { } P(bool) { } };
struct Q { const char *s; int n; };
struct T { int a; int b; };
template <class X> int f(X) { return 1; }
inline int f(P &) { return 2; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("%d ", f(e0));
  printf("%d ", f(t));
  printf("%d ", f(std::move(q)));
  printf("%d ", f(&q));
  printf("%d ", f({p}));
  printf("%d ", f(s));
  printf("%d ", f(x));
  printf("%d ", f("s"));
  printf("%d ", f(P()));
  printf("%d ", f(cq));
  printf("- ");
  printf("%d ", f(std::move(p)));
  printf("\n"); }
}
namespace m4 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { operator double() const { return {}; } };
struct Q { Q() { } Q(unsigned) { } };
struct T : P { int d = 0; };
inline int f(const T &) { return 1; }
inline int f(Q &) { return 2; }
inline int f(const T &&) { return 3; }
template <class X> int f(X) { return 4; }
template <class X> int f(X &&) { return 5; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", f({}));
  printf("%d ", f({{}}));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n"); }
}
namespace m5 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { operator unsigned() const { return {}; } };
struct Q { int a = 1; double b = 2; };
struct T { T() { } explicit T(const char *) { } T(unsigned, int) { } };
inline int f(const Q &) { return 1; }
inline int f(T) { return 2; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("%d ", f(q));
  printf("%d ", f(t));
  printf("- ");
  printf("- ");
  printf("%d ", f(std::move(t)));
  printf("- ");
  printf("- ");
  printf("%d ", f(ct));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n"); }
}
namespace m6 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { P() { } P(double) { } P(char, const char *) { } };
struct Q : P { int d = 0; };
struct T : Q { int d = 0; };
inline int f(T *) { return 1; }
inline int f(T &&) { return 2; }
inline int f(P) { return 3; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("%d ", f(P()));
  printf("%d ", f(x));
  printf("%d ", f(T()));
  printf("%d ", f(Q()));
  printf("%d ", f({p}));
  printf("- ");
  printf("%d ", f(ct));
  printf("%d ", f({1, 2}));
  printf("%d ", f(true));
  printf("%d ", f(std::move(p)));
  printf("- ");
  printf("%d ", f(nullptr));
  printf("\n"); }
}
namespace m7 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { P() { } template <class X> P(X *) { } };
struct Q { Q() { } explicit Q(double) { } Q(long, int) { } };
struct T : Q { int d = 0; };
template <class X> int f(X *, const T &) { return 1; }
template <class X> int f(X &&, Q *) { return 2; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", f(1.5, 0));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n"); }
}
namespace m8 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { operator char() const { return {}; } };
struct Q { Q() { } Q(const char *) { } };
struct T { T() { } T(char) { } };
template <class X> int f(X &&, const E &) { return 1; }
inline int f(const bool &, const bool &) { return 2; }
inline int f(P &, T) { return 3; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("%d ", f("s", P()));
  printf("- ");
  printf("%d ", f(p, std::move(p)));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", f(1.5, e0));
  printf("%d ", f(&cp, &cp));
  printf("- ");
  printf("- ");
  printf("\n"); }
}
namespace m9 {
enum E { e0, e1 }; enum class F { f0, f1 };
struct P { int a = 1; double b = 2; };
struct Q { Q() { } Q(char) { } Q(bool, char) { } };
struct T : P { int d = 0; };
inline int f(T) { return 1; }
inline int f(const E &) { return 2; }
inline P p; inline Q q; inline T t; inline const P cp{}; inline const Q cq{}; inline const T ct{}; inline int i = 1; inline double x = 1; inline const char *s = "";
inline void run() {
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", f(e0));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", f(ct));
  printf("- ");
  printf("- ");
  printf("\n"); }
}
int main() {
  m0::run();
  printf("%d ", m0::f(1));
  printf("- ");
  printf("%d ", f(std::move(m0::p)));
  printf("%d ", m0::f(m0::Q()));
  printf("%d ", m0::f('a'));
  printf("%d ", m0::f(m0::e0));
  printf("\n");
  m1::run();
  printf("- ");
  printf("%d ", m1::f(m1::T(), 1));
  printf("- ");
  printf("%d ", m1::f('a', 1));
  printf("%d ", m1::f(m1::i, 1));
  printf("- ");
  printf("\n");
  m2::run();
  printf("- ");
  printf("%d ", f(m2::t));
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n");
  m3::run();
  printf("%d ", m3::f(&m3::cp));
  printf("%d ", m3::f(1));
  printf("%d ", m3::f(std::move(m3::q)));
  printf("%d ", m3::f(m3::p));
  printf("%d ", f(m3::Q()));
  printf("%d ", m3::f(0));
  printf("\n");
  m4::run();
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n");
  m5::run();
  printf("- ");
  printf("- ");
  printf("- ");
  printf("%d ", m5::f(m5::Q()));
  printf("- ");
  printf("- ");
  printf("\n");
  m6::run();
  printf("%d ", m6::f('a'));
  printf("%d ", m6::f(std::move(m6::q)));
  printf("%d ", f(std::move(m6::t)));
  printf("- ");
  printf("%d ", m6::f(m6::Q()));
  printf("%d ", m6::f(m6::e0));
  printf("\n");
  m7::run();
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n");
  m8::run();
  printf("%d ", m8::f('a', 1));
  printf("- ");
  printf("%d ", m8::f(&m8::q, 1));
  printf("- ");
  printf("%d ", m8::f("s", 1));
  printf("- ");
  printf("\n");
  m9::run();
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("- ");
  printf("\n");
  return 0; }
