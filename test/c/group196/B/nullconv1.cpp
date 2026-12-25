// C++'s NULL for a value that is no pointer and in an operator, at each place, by a macro and in a template (1.6.214)
#include <cstddef>
#define ZERO NULL
#define NP nullptr
#define DECL(x) int x = NULL
#define DE2 int de2 = NULL
struct B { bool a : 1; int b : 3; };
enum E { e1 };
void f(int, bool, double);
void v(...);
int g(int *p, long l, short s) {
  int a = ZERO; DECL(b); DE2;
  int c =
    NULL;
  bool n = nullptr == p; bool m(nullptr); if (nullptr) a++; if (!NULL) a++; if (!nullptr) a++;
  while (NULL) a++; for (; NULL;) a++; do a++; while (NULL); a = NULL ? 1 : 2; a = NULL && a; a = a || NULL;
  f(NULL,
    NULL, NULL);
  v(NULL, 1); p = p + NULL; l = l + NULL; l = NULL - l; l = NULL + NULL; l |= NULL; l = l & NULL; l = ~NULL; l = -NULL; l = +NULL; a = -NULL;
  if (l == NULL) a++; if (NULL != s) a++; if (s < NULL) a++; if (NULL == NULL) a++; if (NULL == nullptr) a++; if (E::e1 == NULL) a++;
  a = (NULL); a = (int)NULL; a = static_cast<int>(NULL); a = int(NULL); long w = NULL; ptrdiff_t pd = NULL; size_t sz = NULL; unsigned char uc = NULL;
  B bf = { NULL, NULL }; bf.b = NULL; a = l ? NULL : 1; l = l ? NULL : 1; l = l ? NULL : 1.5; long long ll = NULL;
  const int ci = NULL; const int &ri = NULL; int d{NULL}; auto x = NULL; l = sizeof(x);
  switch (a) { case NULL: a = 1; } int *q = l ? NULL : p; q = NULL; q = l ? p : NULL; a = p == NULL; a = NULL * 2.5;
  return NULL;
}
int gg = NULL; double gd = NULL; bool gb = NULL; int ga[2] = { NULL, 1 };
template <class T> T tf(T a) { T b = NULL; return b; }
template <class T> int tg(T a) { int b = NULL; return a + NULL; }
int h() { return tf(3) + tf(3.5) + tg(1); }
