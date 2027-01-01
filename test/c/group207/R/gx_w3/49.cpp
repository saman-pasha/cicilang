struct N { N(double) = delete; N(int, int) {} N(char *); };
void k() { double d = 1;
  N &&x = d;
  const N &y = d; N &&z = 1.5; }
