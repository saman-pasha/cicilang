/* a call of another count of arguments than its function's: a library header's function has its note there, clang's builtin none, and
   the first declaration stays the name's where a later one clashes */
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <pthread.h>
static char *getline(FILE *fp) { static char b[4]; return fgets(b, 4, fp); }
int g(int, int, int);
int g(int a) { return a; }
int h(int, int);
static int h(int a) { return a; }
int k(int);
int k(long a);
int k(char a);
int f(FILE *fp, char *p) {
  fopen("a");
  puts("a", "b");
  read(1, p);
  getenv(p, 1);
  setenv(p, p);
  abort(1);
  fread(p);
  pthread_create(0);
  getline(fp);
  g(1);
  g(1, 2, 3);
  h(1);
  k(1, 2);
  return fork(1);
}
