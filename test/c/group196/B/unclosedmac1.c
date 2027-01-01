#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define LOG(fmt, ...) fprintf(stderr, fmt "\n", __VA_ARGS__)
#define MIN(a, b) ((a) < (b) ? (a) : (b))
#define FREE(p) do { free(p); p = NULL; } while (0)
#define PRT(s) puts("a" s)
void a1(char *q, struct timespec ts) {
  LOG(3, 4);
  LOG(q, 4);
  PRT(q);
  PRT(3);
  FREE(3);
  FREE(q + 1);
  int k = MIN(ts, 1);
  k = MIN("a", 2);
  k = MIN(ts, ts);
  k = MIN(q, 3);
}
void a2(char *p, struct tm *t) {
  strftime(0, 3, "y", t);
  strftime(0, "x", "y", t);
  memcpy(0, p, "x");
  memcpy(0, 3, 4);
  strcpy(0, 3);
  strcpy(3, 0);
  strlen(0);
  snprintf(p, "x", 0);
}
