#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>
#include <pthread.h>
#include <unistd.h>
#include <stdarg.h>
int z(char *p, FILE *f, va_list ap) {
  size_t n = strlen(0);
  n += strlen(0);
  memcpy(p, 0, 3);
  memcpy(0, 0, 0);
  strcpy(p, 0);
  fclose(0);
  fclose(0);
  free(0);
  time(0);
  time(0);
  qsort(0, 1, 2, 0);
  fputs(0, f);
  printf(0);
  strtol(0, 0, 10);
  strtol(p, 0, 10);
  strtok(0, " ");
  strtok(0, 0);
  setvbuf(f, 0, 0, 0);
  execl("a", "b", 0);
  execl("a", "b", 0);
  execl("a", "b", (char *)0);
  execl("a", "b", "c");
  pthread_mutex_lock(0);
  vprintf(0, ap);
  fprintf(0, "a");
  snprintf(0, 0, "a");
  setenv(0, 0, 1);
  unlink(0);
  if (n == 0) return (int)n;
  return strcmp(0, p) + memcmp(p, 0, 1);
}
