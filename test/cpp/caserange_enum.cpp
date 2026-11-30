enum { A = 1, B = 5 };
int f(int x) {
  switch (x) {
  case A ... B: return 1;
  case 3: return 2;
  }
  return 0;
}
