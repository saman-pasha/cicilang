 int c[2] = {4, 5};
 int f(int q) {
   const int *p = c;
   constexpr int z = p[1];
   int *const cp = c;
   constexpr int y = cp[1];
   constexpr int *const cq = c;
   constexpr int x = *cq;
   return 0; }
 int g() { const int *p = c; constexpr int z = p[1]; return z; }
 int main() { return f(1); }
