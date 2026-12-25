// `a && b || c' where a truth value is taken: a loop's condition, a conditional's, under `!' and in an if's operands (1.6.196)
int f(int a, int b, int c) {
  int r = 0;
  while (a && b || c) { a--; c = 0; }
  do r++; while (a && b || c);
  for (; a || b && c;) c--;
  r += a && b || c ? 1 : 2;
  r += !(a && b || c);
  if (r || a && b) r++;
  if (!(a || b && c) && (r || a && c)) r++;
  return r; }
