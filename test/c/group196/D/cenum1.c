enum { A = 1 << -1, B = 1 << 33, C = 8 >> -1, D = -1 << 2, F = -8 >> 1, G = 1 << 31, H = 3 << 31 };
int main(void) { return A + B + C + D + F + (G < 0) + (H < 0); }
