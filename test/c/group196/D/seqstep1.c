int f(int i, unsigned u) {
  for (i = 0; i < 3; i = i++ + 1) { int k = i++ + i; i = k; }
  for (; u >= 0; u = u++) if (u < 0) i = i++;
  for (;; i = i++) { for (;; i += i++) { i ^= i++; } }
  for (;; u = 1u << 40) { u == 3; }
  return i; }
int main(void) { return 0; }
int f2(int i) { for (;; i = i++) { if (i) break; return 2; } return i; }
int f3(int i) { for (;; i = i++) { if (i) continue; return 2; } return i; }
int f4(int i) { for (;; i = i++) { if (i) i--; else return 2; } return i; }
int f5(int i) { for (;; i = i++) { while (1) { if (i) continue; } } return i; }
int f6(int i) { for (;; i = i++) return i; return 0; }
