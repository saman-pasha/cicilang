int main() { enum { A = 3, B = A + 1 }; enum { C = A * B, D = C + sizeof(int) }; int x = 4; { enum { E = A }; enum class F { G = B, H = G + 1 }; const int k = 5; constexpr int m = 6; enum { I = k + m, J = I - A }; }
  return x; }
