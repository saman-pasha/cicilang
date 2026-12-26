struct T { int v; T(int a = 7) : v(a) {} ~T() {} };
int main() {
  T (*q)[2] = new T[2][2]{{1, 2, 3}, {3}};
  delete[] q; return 0; }
