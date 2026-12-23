enum E { A, B, C }; 
int g(int i, int j, bool b) {
  int r = (i < j) == 2;
  r += b == 2;
  r += !i == 2;
  r += (i < j) < 0;
  r += b > 1;
  if (i << 3) r++;
  if (1 << 3) r++;
  if (i ? 1 : 2) r++;
  if (i ? 3 : 4) r++;
  bool c = i << 2;
  bool d = i ? 1 : 2;
  r += (i ? 5 : 0) && i;
  return r + c + d;
}
