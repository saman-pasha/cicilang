int f(int i, long l, unsigned u, unsigned long ul, short s) {
  int r = (i < u) + (l < ul);
  r += (i < u) || (l < ul) || (s < u);
  if ((i < u) && (l < ul)) r++;
  r += (i < u); r += (l < ul);
  return r ? (i < u) : (l < ul);
}
