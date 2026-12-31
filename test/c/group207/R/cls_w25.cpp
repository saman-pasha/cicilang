struct A { int x; int g(); };
int main() { int A::*p = &A::x; p++;
  ++p;
  p--;
  p + 1;
  p += 1;
  -p;
  p < p;
  int (A::*q)() = &A::g; q++;
  p - p;
  *p; }
