int k(int a) { a++; { const *b = &a;
  return *b; } }
