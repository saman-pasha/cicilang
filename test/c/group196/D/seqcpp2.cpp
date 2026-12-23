int f(int, int);
struct S { int operator[](int) const; S &operator+=(int); int m; S(int, int); };
int g(int i, int *a, S &s) {
  int j{i++ + i};
  int b[2] = {i++, i};
  S t(i++, i++);
  S u{i++, i++};
  auto l = [&] { return i++ + i; };
  a[i++] = i++;
  s.m = i++ + i--;
  int c = (i++ && i) || i++;
  int d = i ? i++ : i--;
  static_cast<int>(i++) + i;
  return j + b[0] + t.m + u.m + l() + c + d + (*a)++ + *a;
}

int main() { return 0; }
