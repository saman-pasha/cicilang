constexpr int ptr() { int *p = new int(3);
  return *p; }
constexpr int x12 = ptr();
