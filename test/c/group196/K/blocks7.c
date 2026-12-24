int m(int (^b)(void), int (^c)(void), void (^v)(int)) {
  int n = b == c;
  n += b < c;
  b++;
  *b;
  b + 1;
  n = b == v;
  n = b == 0;
  n = b - c;
  n = -b;
  n = b * 2;
  n = b[0];
  n = b == n;
  n += b;
  b += 1;
  n = b && c;
  switch (b) { default: ; }
  return n;
}
