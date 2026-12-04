/* clang's _chk builtins, the C library's __memcpy_chk and kin: each checks the object's size at run time (1.6.112), in C++; those that
   glibc and Apple's libc both define */
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <signal.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>
#include <fcntl.h>
static int vs(char *d, size_t n, const char *f, ...) { va_list ap; va_start(ap, f); int r = __builtin___vsnprintf_chk(d, n, 0, __builtin_object_size(d, 0), f, ap); va_end(ap); return r; }
static void overflow(size_t n) { char b[4]; char s[32] = "abcdefghijklmnopqrstuvwxyz"; __builtin___memcpy_chk(b, s, n, __builtin_object_size(b, 0)); printf("%c\n", b[0]); }
int main(void) {
  char b[8]; char d[32]; char *p; volatile int one = 1;
  __builtin___memcpy_chk(b, "abcdefg", 8, __builtin_object_size(b, 0));
  __builtin___memset_chk(d, 'x', 15, __builtin_object_size(d, 0)); d[15] = 0;
  printf("%s %s\n", b, d);
  __builtin___strcpy_chk(d, b, __builtin_object_size(d, 0));
  __builtin___strcat_chk(d, "hi", __builtin_object_size(d, 0));
  __builtin___strncat_chk(d, "jklmn", 3, __builtin_object_size(d, 0));
  printf("%s %zu\n", d, strlen(d));
  __builtin___memmove_chk(d + 1, d, 3, __builtin_object_size(d + 1, 0));
  p = __builtin___stpcpy_chk(d + 4, "-end", __builtin_object_size(d + 4, 0));
  printf("%s %td\n", d, p - d);
  __builtin___strncpy_chk(b, "xyz", 4, __builtin_object_size(b, 0));
  printf("%s %s\n", d, b);
  __builtin___sprintf_chk(d, 0, __builtin_object_size(d, 0), "%d-%s", one, b);
  __builtin___snprintf_chk(b, 8, 0, __builtin_object_size(b, 0), "%d", 123456789);
  printf("%s %s\n", b, d);
  int r = vs(d, sizeof d, "%s+%d", "v", 7);
  printf("%s %d\n", d, r);
  fflush(stdout);
  pid_t c = fork();
  if (c == 0) { int nul = open("/dev/null", O_WRONLY); dup2(nul, 2); overflow((size_t)one + 8); _exit(0); }   /* the library's words to no file */
  int st; waitpid(c, &st, 0);
  printf("child: %s %d\n", WIFSIGNALED(st) ? "signal" : "exit", WIFSIGNALED(st) ? WTERMSIG(st) : WEXITSTATUS(st));
  return 0;
}
