int f(double d) {
  switch (1) {
  case 1 ... d: return 1;
  }
  return 0;
}
