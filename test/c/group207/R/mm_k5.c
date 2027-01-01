void a(float f, double *p) {
  do { f -= 1; }
  while (f
    + *p);
  do f--; while (f && *p);
  do { do f--; while (*p); } while (!f);
}
