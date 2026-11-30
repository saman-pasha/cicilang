int f(int x) {
  switch (x) {
  case 4: return 2;
  case 1 ... 9: return 1;
  }
  return 0;
}
