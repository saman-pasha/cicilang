int f(int x) {
  switch (x) {
  case 1 ... 3: return 1;
  case 7: return 3;
  case 3 ... 9: return 2;
  case 2: return 5;
  case 20 ... 30: return 4;
  case 25 ... 26: return 4;
  }
  return 0;
}
