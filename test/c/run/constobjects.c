/* const objects of static storage are read-only data (C17 6.7.3/7; 1.6.172): a write through a cast traps, each in a child of
   its own; an object that is not const, and one that owns, is written as before */
#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <sys/wait.h>
#include <unistd.h>
const int t[3] = {1, 2, 3};
static const char name[] = "abc";
const double d = 2.5;
const struct P { int a; const char *s; } rec = { 4, "x" };
static const int *const ptrs[2] = { &t[0], &t[2] };
typedef const int ci;
ci tc = 8;
const int tent;
static const int grid[2][2] = { {1, 2}, {3, 4} };
int mut = 5;
static int cell[2] = { 6, 7 };
static int write_at(void *p) { void *volatile q = p; *(volatile char *)q = 99; return *(volatile char *)q; }   /* through a volatile pointer: the store is made */
static int child(void *p) {
  fflush(stdout);
  pid_t pid = fork();
  if (pid == 0) _Exit(write_at(p) == 99 ? 0 : 1);
  int st = 0; waitpid(pid, &st, 0);
  return WIFSIGNALED(st) && WTERMSIG(st) == SIGSEGV;
}
int main(void) {
  static const int loc[2] = { 7, 8 };
  printf("%d %s %g %d %d %d %d %d %d\n", t[1], name, d, rec.a, *ptrs[1], tc, tent, grid[1][0], loc[1]);
  printf("%d %d %d %d %d %d %d %d %d\n", child((void *)&t[1]), child((void *)name), child((void *)&d), child((void *)&rec.a), child((void *)&ptrs[0]), child((void *)&tc), child((void *)&tent), child((void *)&grid[1][1]), child((void *)&loc[0]));
  printf("%d %d %d %d\n", child(&mut), child(&cell[1]), write_at(&mut), write_at(&cell[0]));
  return 0;
}
