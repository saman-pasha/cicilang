// a pure slot holds the runtime's `__cxa_pure_virtual' (Itanium 2.5.3; 1.6.172): a call of a pure function while the abstract
// class's constructor runs ends the program by abort, each case in a child of its own; the classes' tables are constants, and a
// write of one traps
#include <cstdio>
#include <csignal>
#include <cstdlib>
#include <sys/wait.h>
#include <unistd.h>
struct P { P() { poke(this); } static void poke(P *p) { if (armed) p->g(); } virtual int g() = 0; virtual int h() { return 5; } virtual ~P() {} static int armed; };
int P::armed = 0;
struct Q : P { int g() override { return 7; } };
struct R { virtual int a() = 0; virtual int b() = 0; };
struct T2 : R { int a() override { return 1; } int b() override { return 2; } };
struct V { virtual int g() { return 9; } };
static int child(int which) {
  std::fflush(stdout);
  pid_t pid = fork();
  if (pid == 0) {
    std::freopen("/dev/null", "w", stderr);
    if (which == 0) { P::armed = 1; Q q; std::_Exit(q.g()); }
    V v; void **volatile slots = *(void ***)&v; slots[0] = nullptr; std::_Exit(v.g());   // through a volatile pointer: the store is made
  }
  int st = 0; waitpid(pid, &st, 0);
  return WIFSIGNALED(st) ? WTERMSIG(st) : -WEXITSTATUS(st);
}
int main() {
  T2 t; R *r = &t; Q q;
  std::printf("%d %d %d %d\n", r->a(), r->b(), q.g(), q.h());
  std::printf("pure call: %s\n", child(0) == SIGABRT ? "abort" : "other");
  std::printf("table write: %s\n", child(1) == SIGSEGV ? "trap" : "other");
  return 0;
}
