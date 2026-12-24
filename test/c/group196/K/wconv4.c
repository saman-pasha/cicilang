void a(int i, unsigned u) { do { i = u; } while (u); }
void b(int i, unsigned u, float f) { do { i = u; }
  while (f); }
void c(int i, unsigned u) { for (int k = u; ; k = u) { switch (u) { case 1: break; } }
  do { i = u; } while (u); }
void d(int i, unsigned u) { for (;;) { i = u; if (u) return; } i = u; }
