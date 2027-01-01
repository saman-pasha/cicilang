struct U { friend int f(U, int) { return 1; }
  friend int f(U, double) { return 1; }
  friend int operator*(U, int) { return 1; }
  friend int operator*(U, double) { return 1; } };
int main() {
  U u;
  (void)f(u, 1L);
  (void)(u * 1L);
  (void)(u * "a");
  (void)f(u, "a");
  return 0;
}
