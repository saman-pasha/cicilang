/* -fsanitize=function (1.6.214): a call through a pointer to a function of another type is found by the hash of the type's name, clang's */
#include <signal.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>
struct S { int a; };
enum E { A };
int f1(int a) { return a; }
long f2(long a, struct S *s) { return a + (s != 0); }
void f3(const char *f, ...) { (void)f; }
int f4(int (*g)(int), int x[3], double d, enum E e, _Bool b, unsigned long long u, signed char c) { return g(x[0]) + (int)d + e + b + (int)u + c; }
static int f5(void) { return 5; }
int f6() { return 6; }
typedef int (*fp)(int);
#define TRY(e) do { fflush(stdout); pid_t p = fork(); int st; if (p == 0) { e; fflush(stdout); _exit(0); } waitpid(p, &st, 0); puts(WIFSIGNALED(st) ? #e " traps" : #e " runs"); } while (0)
int main(void) {
  int x[3] = { 1, 2, 3 }; struct S s = { 1 };
  fp p1 = f1, p2 = (fp)f2, p3 = (fp)f5; long (*q2)(long, struct S *) = f2; void (*q3)(const char *, ...) = f3;
  int (*q4)(int (*)(int), int *, double, enum E, _Bool, unsigned long long, signed char) = f4; int (*q5)(void) = f5; int (*q6)() = f6; int (*q7)(const char *) = puts;
  int (*w4)(int (*)(long), int *, double, enum E, _Bool, unsigned long long, signed char) = (int (*)(int (*)(long), int *, double, enum E, _Bool, unsigned long long, signed char))f4;
  TRY(p1(1)); TRY(p2(1)); TRY(p3(1)); TRY(q2(1, &s)); TRY(q3("a", 1)); TRY(q4(f1, x, 1.5, A, 1, 2, 3)); TRY(q5()); TRY(q6()); TRY(q7("lib")); TRY(w4((int (*)(long))f1, x, 1.5, A, 1, 2, 3));
  return 0; }
