// a for's name that its body's block declares again: the loop goes on, and the name ends with it
int g(int);
int w2() { for (int i = 0; i < 3; i++) { int i = 1; g(i); zz(); } return i; }
int w3() { for (int i = 0, k = 1; i < 3; i++) { int i = 1, j = 2; int k = 3; g(j + k); }
  return i; }
int w4() { for (int i = 0; i < 3; i++) { { int i = 1; g(i); } } return i; }
int w5() { return i; }
