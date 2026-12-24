#include <dlfcn.h>
extern "C" int printf(const char *, ...);
struct S { int f() { return 1; } int g(); virtual int h() { return 3; } };
int S::g() { return 2; }
inline int in(int x) { return x; }
template <class T> T plain(T x) { return x; }
template <class T> inline T marked(T x) { return x; }
int use(S *s) { return s->f() + s->g() + s->h() + in(1) + plain(2) + marked(3); }
int main() {
  S s; printf("%d\n", use(&s));
  const char *names[] = {"_ZN1S1fEv", "_ZN1S1gEv", "_ZN1S1hEv", "_Z2ini", "_Z5plainIiET_S0_", "_Z6markedIiET_S0_"};
  for (int i = 0; i < 6; i++) printf("%s %d\n", names[i], dlsym(RTLD_DEFAULT, names[i]) != nullptr);
  return 0;
}
