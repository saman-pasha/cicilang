// The values of conditions that are assignments, a condition's declarations and statements with an empty body in C++ (1.6.107).
#include <cstdio>
int g(void);
int run(int argc) {
  int x = argc, r = 0;
  if (x); else r++;
  if (x)
    ;
  if (x) {}
  if (argc);
  switch (x);
  if (x = 2) r++;
  while ((x = 0)) ;
  do r++; while (x = 0);
  for (; x = 0; ) ;
  r += (x = 1) ? 1 : 0;
  if (!(x = 1)) r++;
  if (x = 1 && r) r++;
  if (x = g()) r++; if ((x = 3)) r++; if (x = 4) r++;
  while (x = 0) r--;
  do { r++; } while (x = 0);
  if (x == 1) if (x = 5) r++;
  for (int i = 0; i = 0; ) ;
  if (int y = g()) r += y;
  while (int z = 0) r += z;
  if (const char *q = 0) r++;
  return r;
}
int g(void) { return 1; }
int main(int argc, char **argv) {
  (void)argv;
  std::printf("%d %d %d\n", run(argc), run(argc + 1), run(0));
  return 0;
}
